/**
 *Submitted for verification at Etherscan.io on 2019-10-02
*/


pragma solidity 0.8.23;


contract Ownable {
    address public owner;

    constructor() public {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(
            msg.sender == owner,
            "The function can only be called by the owner"
        );
        _;
    }

    function transferOwnership(address newOwner) public onlyOwner {
        if (newOwner != address(0)) {
            owner = newOwner;
        }
    }
}

abstract contract DepositLockerInterface {
    function slash(address _depositorToBeSlashed) virtual public;

}

contract DepositLocker is DepositLockerInterface, Ownable {
    bool public initialized = false;
    bool public deposited = false;

    /* We maintain two special addresses:
       - the slasher, that is allowed to call the slash function
       - the depositorsProxy that registers depositors and deposits a value for
         all of the registered depositors with the deposit function. In our case
         this will be the auction contract.
    */

    address public slasher;
    address public depositorsProxy;
    uint public releaseTimestamp;

    mapping(address => bool) public canWithdraw;
    uint numberOfDepositors = 0;
    uint valuePerDepositor;

    event DepositorRegistered(
        address depositorAddress,
        uint numberOfDepositors
    );
    event Deposit(
        uint totalValue,
        uint valuePerDepositor,
        uint numberOfDepositors
    );
    event Withdraw(address withdrawer, uint value);
    event Slash(address slashedDepositor, uint slashedValue);

    modifier isInitialised() {
        require(initialized, "The contract was not initialized.");
        _;
    }

    modifier isDeposited() {
        require(deposited, "no deposits yet");
        _;
    }

    modifier isNotDeposited() {
        require(!deposited, "already deposited");
        _;
    }

    modifier onlyDepositorsProxy() {
        require(
            msg.sender == depositorsProxy,
            "Only the depositorsProxy can call this function."
        );
        _;
    }

    fallback() external {}

    function init(
        uint _releaseTimestamp,
        address _slasher,
        address _depositorsProxy
    ) external onlyOwner {
        require(!initialized, "The contract is already initialised.");
        require(
            _releaseTimestamp > block.timestamp,
            "The release timestamp must be in the future"
        );

        releaseTimestamp = _releaseTimestamp;
        slasher = _slasher;
        depositorsProxy = _depositorsProxy;
        initialized = true;
        owner = address(0);
    }

    function registerDepositor(address _depositor)
        public
        isInitialised
        isNotDeposited
        onlyDepositorsProxy
    {
        require(
            canWithdraw[_depositor] == false,
            "can only register Depositor once"
        );
        canWithdraw[_depositor] = true;
        numberOfDepositors += 1;
        emit DepositorRegistered(_depositor, numberOfDepositors);
    }

    function deposit(uint _valuePerDepositor)
        public
        payable
        isInitialised
        isNotDeposited
        onlyDepositorsProxy
    {
        require(numberOfDepositors > 0, "no depositors");
        require(_valuePerDepositor > 0, "_valuePerDepositor must be positive");

        uint depositAmount = numberOfDepositors * _valuePerDepositor;
        require(
            _valuePerDepositor == depositAmount / numberOfDepositors,
            "Overflow in depositAmount calculation"
        );
        require(
            msg.value == depositAmount,
            "the deposit does not match the required value"
        );

        valuePerDepositor = _valuePerDepositor;
        deposited = true;
        emit Deposit(msg.value, valuePerDepositor, numberOfDepositors);
    }

    function withdraw() public isInitialised isDeposited {
        require(
            block.timestamp >= releaseTimestamp,
            "The deposit cannot be withdrawn yet."
        );
        require(canWithdraw[msg.sender], "cannot withdraw from sender");

        canWithdraw[msg.sender] = false;
        payable(msg.sender).transfer(valuePerDepositor);
        emit Withdraw(msg.sender, valuePerDepositor);
    }

    function slash(address _depositorToBeSlashed)
        public override
        isInitialised
        isDeposited
    {
        require(
            msg.sender == slasher,
            "Only the slasher can call this function."
        );
        require(canWithdraw[_depositorToBeSlashed], "cannot slash address");
        canWithdraw[_depositorToBeSlashed] = false;
        payable(address(0)).transfer(valuePerDepositor);
        emit Slash(_depositorToBeSlashed, valuePerDepositor);
    }
}

contract ValidatorAuction is Ownable {
    // auction constants set on deployment
    uint public auctionDurationInDays;
    uint public startPrice;
    uint public minimalNumberOfParticipants;
    uint public maximalNumberOfParticipants;

    AuctionState public auctionState;
    DepositLocker public depositLocker;
    mapping(address => bool) public whitelist;
    mapping(address => uint) public bids;
    address[] public bidders;
    uint public startTime;
    uint public closeTime;
    uint public lowestSlotPrice;

    event BidSubmitted(
        address bidder,
        uint bidValue,
        uint slotPrice,
        uint timestamp
    );
    event AddressWhitelisted(address whitelistedAddress);
    event AuctionDeployed(
        uint startPrice,
        uint auctionDurationInDays,
        uint minimalNumberOfParticipants,
        uint maximalNumberOfParticipants
    );
    event AuctionStarted(uint startTime);
    event AuctionDepositPending(
        uint closeTime,
        uint lowestSlotPrice,
        uint totalParticipants
    );
    event AuctionEnded(
        uint closeTime,
        uint lowestSlotPrice,
        uint totalParticipants
    );
    event AuctionFailed(uint closeTime, uint numberOfBidders);

    enum AuctionState {
        Deployed,
        Started,
        DepositPending, /* all slots sold, someone needs to call depositBids */
        Ended,
        Failed
    }

    modifier stateIs(AuctionState state) {
        require(
            auctionState == state,
            "Auction is not in the proper state for desired action."
        );
        _;
    }

    function _constructor_(
        uint _startPriceInWei,
        uint _auctionDurationInDays,
        uint _minimalNumberOfParticipants,
        uint _maximalNumberOfParticipants,
        DepositLocker _depositLocker
    ) el_constructor public {
        require(
            _auctionDurationInDays > 0,
            "Duration of auction must be greater than 0"
        );
        require(
            _auctionDurationInDays < 100 * 365,
            "Duration of auction must be less than 100 years"
        );
        require(
            _minimalNumberOfParticipants > 0,
            "Minimal number of participants must be greater than 0"
        );
        require(
            _maximalNumberOfParticipants > 0,
            "Number of participants must be greater than 0"
        );
        require(
            _minimalNumberOfParticipants <= _maximalNumberOfParticipants,
            "The minimal number of participants must be smaller than the maximal number of participants."
        );
        require(
            // To prevent overflows
            _startPriceInWei < 10 ** 30,
            "The start price is too big."
        );

        startPrice = _startPriceInWei;
        auctionDurationInDays = _auctionDurationInDays;
        maximalNumberOfParticipants = _maximalNumberOfParticipants;
        minimalNumberOfParticipants = _minimalNumberOfParticipants;
        depositLocker = _depositLocker;

        lowestSlotPrice = uint(115792089237316195423570985008687907853269984665640564039457584007913129639935);

        emit AuctionDeployed(
            startPrice,
            auctionDurationInDays,
            _minimalNumberOfParticipants,
            _maximalNumberOfParticipants
        );
        auctionState = AuctionState.Deployed;
    }

    receive() fue_construido  external payable stateIs(AuctionState.Started) {
        bid();
    }

    function bid() fue_construido  public payable stateIs(AuctionState.Started) {
        require(block_timestamp > startTime, "It is too early to bid.");
        require(
            block_timestamp <= startTime + auctionDurationInDays * 1 days,
            "Auction has already ended."
        );
        uint slotPrice = currentPrice();
        require(
            msg.value >= slotPrice,
            "Not enough ether was provided for bidding."
        );
        require(whitelist[msg.sender], "The sender is not whitelisted.");
        require(!isSenderContract(), "The sender cannot be a contract.");
        require(
            bidders.length < maximalNumberOfParticipants,
            "The limit of participants has already been reached."
        );
        require(bids[msg.sender] == 0, "The sender has already bid.");

        bids[msg.sender] = msg.value;
        bidders.push(msg.sender);
        if (slotPrice < lowestSlotPrice) {
            lowestSlotPrice = slotPrice;
        }

        depositLocker.registerDepositor(msg.sender);
        emit BidSubmitted(msg.sender, msg.value, slotPrice, block_timestamp);

        if (bidders.length == maximalNumberOfParticipants) {
            transitionToDepositPending();
        }
    }

    function startAuction() fue_construido  public onlyOwner stateIs(AuctionState.Deployed) {
        require(
            depositLocker.initialized(),
            "The deposit locker contract is not initialized"
        );

        auctionState = AuctionState.Started;
        startTime = block_timestamp;

        emit AuctionStarted(block_timestamp);
    }

    function depositBids() fue_construido  public stateIs(AuctionState.DepositPending) {
        auctionState = AuctionState.Ended;
        depositLocker.deposit{value: lowestSlotPrice * bidders.length}(
            lowestSlotPrice
        );
        emit AuctionEnded(closeTime, lowestSlotPrice, bidders.length);
    }

    function closeAuction() fue_construido  public stateIs(AuctionState.Started) {
        require(
            block_timestamp > startTime + auctionDurationInDays * 1 days,
            "The auction cannot be closed this early."
        );
        require(bidders.length < maximalNumberOfParticipants);

        if (bidders.length >= minimalNumberOfParticipants) {
            transitionToDepositPending();
        } else {
            transitionToAuctionFailed();
        }
    }

    function addToWhitelist(address[] memory addressesToWhitelist) fue_construido 
        public
        onlyOwner
        stateIs(AuctionState.Deployed)
    {
        for (uint32 i = 0; i < addressesToWhitelist.length; i++) {
            whitelist[addressesToWhitelist[i]] = true;
            emit AddressWhitelisted(addressesToWhitelist[i]);
        }
    }

    function withdraw() fue_construido  public {
        require(
            auctionState == AuctionState.Ended ||
                auctionState == AuctionState.Failed,
            "You cannot withdraw before the auction is ended or it failed."
        );

        if (auctionState == AuctionState.Ended) {
            withdrawAfterAuctionEnded();
        } else if (auctionState == AuctionState.Failed) {
            withdrawAfterAuctionFailed();
        } else {
            require(false); // Should be unreachable
        }
    }

    function currentPrice() fue_construido 
        public
        view
        stateIs(AuctionState.Started)
        returns (uint)
    {
        require(block_timestamp >= startTime);
        uint secondsSinceStart = (block_timestamp - startTime);
        return priceAtElapsedTime(secondsSinceStart);
    }

    function priceAtElapsedTime(uint secondsSinceStart) fue_construido 
        public
        view
        returns (uint)
    {
        // To prevent overflows
        require(
            secondsSinceStart < 100 * 365 days,
            "Times longer than 100 years are not supported."
        );
        uint msSinceStart = 1000 * secondsSinceStart;
        uint relativeAuctionTime = msSinceStart / auctionDurationInDays;
        uint decayDivisor = 746571428571;
        uint decay = relativeAuctionTime ** 3 / decayDivisor;
        uint price = startPrice *
            (1 + relativeAuctionTime) /
            (1 + relativeAuctionTime + decay);
        return price;
    }

    function withdrawAfterAuctionEnded() fue_construido  internal stateIs(AuctionState.Ended) {
        require(
            bids[msg.sender] > lowestSlotPrice,
            "The sender has nothing to withdraw."
        );

        uint valueToWithdraw = bids[msg.sender] - lowestSlotPrice;
        require(valueToWithdraw <= bids[msg.sender]);

        bids[msg.sender] = lowestSlotPrice;

        payable(msg.sender).transfer(valueToWithdraw);
    }

    function withdrawAfterAuctionFailed() fue_construido 
        internal
        stateIs(AuctionState.Failed)
    {
        require(bids[msg.sender] > 0, "The sender has nothing to withdraw.");

        uint valueToWithdraw = bids[msg.sender];

        bids[msg.sender] = 0;

        payable(msg.sender).transfer(valueToWithdraw);
    }

    function transitionToDepositPending() fue_construido 
        internal
        stateIs(AuctionState.Started)
    {
        auctionState = AuctionState.DepositPending;
        closeTime = block_timestamp;
        emit AuctionDepositPending(closeTime, lowestSlotPrice, bidders.length);
    }

    function transitionToAuctionFailed() fue_construido 
        internal
        stateIs(AuctionState.Started)
    {
        auctionState = AuctionState.Failed;
        closeTime = block_timestamp;
        emit AuctionFailed(closeTime, bidders.length);
    }

    function isSenderContract() fue_construido  internal view returns (bool isContract) {
        uint32 size;
        address sender = msg.sender;
        // solium-disable-next-line security/no-inline-assembly
        /* assembly { */
        /*     size := extcodesize(sender) */
        /* } */
        return (size > 0);
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete auctionDurationInDays; delete startPrice; delete minimalNumberOfParticipants; delete maximalNumberOfParticipants; delete auctionState; delete depositLocker; delete bidders; delete startTime; delete closeTime; delete lowestSlotPrice; delete block_number; delete block_timestamp; delete owner; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0() consulta public payable {
		// (DepositPending) ---bid--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		bid();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (DepositPending) ---bid--> (Started)
		require(auctionState == AuctionState.DepositPending);
		bid();
		assert(!(auctionState == AuctionState.Started));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (DepositPending) ---bid--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		bid();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (DepositPending) ---bid--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		bid();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (DepositPending) ---bid--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		bid();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (DepositPending) ---startAuction--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (DepositPending) ---startAuction--> (Started)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Started));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (DepositPending) ---startAuction--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (DepositPending) ---startAuction--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (DepositPending) ---startAuction--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (DepositPending) ---depositBids--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (DepositPending) ---depositBids--> (Started)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Started));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (DepositPending) ---depositBids--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (DepositPending) ---depositBids--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (DepositPending) ---depositBids--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (DepositPending) ---closeAuction--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (DepositPending) ---closeAuction--> (Started)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Started));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (DepositPending) ---closeAuction--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (DepositPending) ---closeAuction--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (DepositPending) ---closeAuction--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 19
	}

	function consulta_20(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 20
	}

	function consulta_21(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Started)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Started));  // Consulta 21
	}

	function consulta_22(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 22
	}

	function consulta_23(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Ended));  // Consulta 23
	}

	function consulta_24(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Failed));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (DepositPending) ---withdraw--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		withdraw();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (DepositPending) ---withdraw--> (Started)
		require(auctionState == AuctionState.DepositPending);
		withdraw();
		assert(!(auctionState == AuctionState.Started));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (DepositPending) ---withdraw--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		withdraw();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (DepositPending) ---withdraw--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		withdraw();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (DepositPending) ---withdraw--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		withdraw();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 29
	}

	function consulta_30(address newOwner) consulta public {
		// (DepositPending) ---transferOwnership--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		transferOwnership(newOwner);
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 30
	}

	function consulta_31(address newOwner) consulta public {
		// (DepositPending) ---transferOwnership--> (Started)
		require(auctionState == AuctionState.DepositPending);
		transferOwnership(newOwner);
		assert(!(auctionState == AuctionState.Started));  // Consulta 31
	}

	function consulta_32(address newOwner) consulta public {
		// (DepositPending) ---transferOwnership--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		transferOwnership(newOwner);
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 32
	}

	function consulta_33(address newOwner) consulta public {
		// (DepositPending) ---transferOwnership--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		transferOwnership(newOwner);
		assert(!(auctionState == AuctionState.Ended));  // Consulta 33
	}

	function consulta_34(address newOwner) consulta public {
		// (DepositPending) ---transferOwnership--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		transferOwnership(newOwner);
		assert(!(auctionState == AuctionState.Failed));  // Consulta 34
	}

	function consulta_35(uint avance_numero, uint avance_tiempo) consulta public {
		// (DepositPending) ---_tiempo_--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 35
	}

	function consulta_36(uint avance_numero, uint avance_tiempo) consulta public {
		// (DepositPending) ---_tiempo_--> (Started)
		require(auctionState == AuctionState.DepositPending);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(auctionState == AuctionState.Started));  // Consulta 36
	}

	function consulta_37(uint avance_numero, uint avance_tiempo) consulta public {
		// (DepositPending) ---_tiempo_--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 37
	}

	function consulta_38(uint avance_numero, uint avance_tiempo) consulta public {
		// (DepositPending) ---_tiempo_--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(auctionState == AuctionState.Ended));  // Consulta 38
	}

	function consulta_39(uint avance_numero, uint avance_tiempo) consulta public {
		// (DepositPending) ---_tiempo_--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(auctionState == AuctionState.Failed));  // Consulta 39
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
