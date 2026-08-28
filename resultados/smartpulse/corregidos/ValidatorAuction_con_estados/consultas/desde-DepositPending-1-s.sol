contract Ownable {
    address public owner;

    constructor() {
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
        if (newOwner != address(0x0)) {
            owner = newOwner;
        }
    }
}

abstract contract DepositLockerInterface {
    function slash(address _depositorToBeSlashed) public virtual;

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
    uint time;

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
        address _depositorsProxy,
        uint _time
    ) external onlyOwner {
        time = _time;
        require(!initialized, "The contract is already initialised.");
        require(
            _releaseTimestamp > time,
            "The release timestamp must be in the future"
        );

        releaseTimestamp = _releaseTimestamp;
        slasher = _slasher;
        depositorsProxy = _depositorsProxy;
        initialized = true;
        owner = address(0x0);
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
        time = time + 1;
        // emit DepositorRegistered(_depositor, numberOfDepositors);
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
            _valuePerDepositor == depositAmount / 1,
            "Overflow in depositAmount calculation"
        );
        require(
            msg.value == depositAmount,
            "the deposit does not match the required value"
        );

        valuePerDepositor = _valuePerDepositor;
        deposited = true;
        // time = time + 1;
        //emit Deposit(msg.value, valuePerDepositor, numberOfDepositors);
    }

    function withdraw() public isInitialised isDeposited {
        require(
            time >= releaseTimestamp,
            "The deposit cannot be withdrawn yet."
        );
        require(canWithdraw[msg.sender], "cannot withdraw from sender");

        canWithdraw[msg.sender] = false;
        time = time + 1;
        //msg.sender.transfer(valuePerDepositor);
        //emit Withdraw(msg.sender, valuePerDepositor);
    }

    function slash(address _depositorToBeSlashed)
        public
        override
        isInitialised
        isDeposited
    {
        require(
            msg.sender == slasher,
            "Only the slasher can call this function."
        );
        require(canWithdraw[_depositorToBeSlashed], "cannot slash address");
        canWithdraw[_depositorToBeSlashed] = false;
        time = time + 1;
        //address(0x0).transfer(valuePerDepositor);
        //emit Slash(_depositorToBeSlashed, valuePerDepositor);
    }
}

contract ValidatorAuction is Ownable {
    // auction constants set on deployment
    uint public auctionDurationInDays;
    uint public startPrice;
    uint public minimalNumberOfParticipants;
    uint public maximalNumberOfParticipants;
    uint time;

    AuctionState public auctionState;
    DepositLocker public depositLocker;
    mapping(address => bool) public whitelist;
    mapping(address => uint) public bids;
    address[] public bidders;
    address[] public biddersArray;
    uint count;
    address[] auxArray;
    address A;
    bool hasA;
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
        DepositLocker _depositLocker,
        uint _time,
        address _A,
        uint _lowestPrice
    ) el_constructor public {
		bidders = new address[](0);
		biddersArray = new address[](0);
		count = 0;
		hasA = false;
        require(
            _auctionDurationInDays >= 0,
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
            _startPriceInWei < 10000000000000000000000000000000,
            "The start price is too big."
        );

        startPrice = _startPriceInWei;
        auctionDurationInDays = _auctionDurationInDays;
        maximalNumberOfParticipants = _maximalNumberOfParticipants;
        minimalNumberOfParticipants = _minimalNumberOfParticipants;
        depositLocker = _depositLocker;

        lowestSlotPrice = _lowestPrice;

        /*emit AuctionDeployed(
            startPrice,
            auctionDurationInDays,
            _minimalNumberOfParticipants,
            _maximalNumberOfParticipants
        );*/
        auctionState = AuctionState.Deployed;
        time = _time;
        A = _A;
        t();
    }

    receive() fue_construido  external payable stateIs(AuctionState.Started) {
        bid();
    }

    function bid() fue_construido  public payable stateIs(AuctionState.Started) {
        require(time > startTime, "It is too early to bid.");
        require(
            time <= startTime + auctionDurationInDays,
            "Auction has already ended."
        );
        uint slotPrice = 1;
        require(
            msg.value >= slotPrice,
            "Not enough ether was provided for bidding."
        );
        //require(whitelist[msg.sender] == true, "The sender is not whitelisted.");
        require(!isSenderContract(), "The sender cannot be a contract.");
        require(
            bidders.length < maximalNumberOfParticipants,
            "The limit of participants has already been reached."
        );
        require(bids[msg.sender] == 0, "The sender has already bid.");

        if (slotPrice < lowestSlotPrice) {
            lowestSlotPrice = slotPrice;
        }
        bids[msg.sender] = msg.value;
        bidders.push(msg.sender);
        biddersArray.push(msg.sender);

        depositLocker.registerDepositor(msg.sender);
        //emit BidSubmitted(msg.sender, msg.value, slotPrice, now);

        if (bidders.length == maximalNumberOfParticipants) {
            transitionToDepositPending();
        }
        
        if (msg.sender == A) {
            hasA = true;
        }

        t();
    }

    function startAuction() fue_construido  public onlyOwner stateIs(AuctionState.Deployed) {
        require(
            depositLocker.initialized(),
            "The deposit locker contract is not initialized"
        );

        auctionState = AuctionState.Started;
        startTime = time;
        t();
        //emit AuctionStarted(now);
    }

    function depositBids() fue_construido  public stateIs(AuctionState.DepositPending) {
        auctionState = AuctionState.Ended;
        // depositLocker.deposit.value(lowestSlotPrice * bidders.length)(
        //     lowestSlotPrice
        // );
        t();
        //emit AuctionEnded(closeTime, lowestSlotPrice, bidders.length);
    }

    function closeAuction() fue_construido  public stateIs(AuctionState.Started) {
        require(
            time > startTime + auctionDurationInDays,
            "The auction cannot be closed this early."
        );
        require(bidders.length < maximalNumberOfParticipants);

        if (bidders.length >= minimalNumberOfParticipants) {
            transitionToDepositPending();
        } else {
            transitionToAuctionFailed();
        }
        t();
    }

    function addToWhitelist(address[] memory addressesToWhitelist) fue_construido 
        public
        onlyOwner
        stateIs(AuctionState.Deployed)
    {
        for (uint32 i = 0; i < addressesToWhitelist.length; i++) {
            whitelist[addressesToWhitelist[i]] = true;
            //emit AddressWhitelisted(addressesToWhitelist[i]);
        }
        //whitelist[A] = true;
        t();
    }

    function withdrawA() fue_construido  public {
        require(
            ((auctionState == AuctionState.Ended ||
                auctionState == AuctionState.Failed)),
            "You cannot withdraw before the auction is ended or it failed."
        );

        require(biddersArray.length > 0 && hasA && msg.sender == A);

        if (auctionState == AuctionState.Ended) {
            withdrawAfterAuctionEnded();
        } else if (auctionState == AuctionState.Failed) {
            withdrawAfterAuctionFailed();
        } else {
            //require(false); // Should be unreachable
        }
        hasA = false;
        biddersArray = remove(msg.sender, biddersArray);
        t();
    }

        function withdrawNoA() fue_construido  public {
        require(
        ((auctionState == AuctionState.Ended ||
                auctionState == AuctionState.Failed) && bids[msg.sender] > 0),
            "You cannot withdraw before the auction is ended or it failed."
        );
        require(biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A);

        if (auctionState == AuctionState.Ended) {
            withdrawAfterAuctionEnded();
        } else if (auctionState == AuctionState.Failed) {
            withdrawAfterAuctionFailed();
        } else {
            //require(false); // Should be unreachable
        }
        biddersArray = remove(msg.sender, biddersArray);
        t();
    }

    function currentPrice() fue_construido 
        public
        view
        stateIs(AuctionState.Started)
        returns (uint)
    {
        require(time >= startTime);
        uint secondsSinceStart = (time - startTime);
        return priceAtElapsedTime(secondsSinceStart);
    }

    function priceAtElapsedTime(uint secondsSinceStart) fue_construido 
        public
        view
        returns (uint)
    {
        // To prevent overflows
        require(
            secondsSinceStart < 100 * 365,
            "Times longer than 100 years are not supported."
        );
        uint msSinceStart = 1000 * secondsSinceStart;
        uint relativeAuctionTime = msSinceStart / 1;
        uint256 decayDivisor = 1;
        uint decay = relativeAuctionTime * relativeAuctionTime * relativeAuctionTime / decayDivisor;
        uint256 price = startPrice *
            (1 + relativeAuctionTime) / 1;
        return price;
    }

    function withdrawAfterAuctionEnded() fue_construido  internal stateIs(AuctionState.Ended) {
        // require(
        //     bids[msg.sender] > lowestSlotPrice,
        //     "The sender has nothing to withdraw."
        // );

        uint valueToWithdraw = bids[msg.sender] - lowestSlotPrice;
        // require(valueToWithdraw <= bids[msg.sender]);

        bids[msg.sender] = lowestSlotPrice;
        // if (lowestSlotPrice == 0) {
           //biddersArray = remove(msg.sender, biddersArray);
        // }

        //msg.sender.transfer(valueToWithdraw);
    }

    function withdrawAfterAuctionFailed() fue_construido 
        internal
        stateIs(AuctionState.Failed)
    {
        require(bids[msg.sender] > 0, "The sender has nothing to withdraw.");

        uint valueToWithdraw = bids[msg.sender];

        bids[msg.sender] = 0;
        //msg.sender.transfer(valueToWithdraw);
    }

    function transitionToDepositPending() fue_construido 
        internal
        stateIs(AuctionState.Started)
    {
        auctionState = AuctionState.DepositPending;
        closeTime = time;
        //emit AuctionDepositPending(closeTime, lowestSlotPrice, bidders.length);
    }

    function remove(address _valueToFindAndRemove, address[] memory _array) fue_construido  private  returns(address[] memory) {

        auxArray = new address[](0); 

        for (uint i = 0; i < _array.length; i++){
            if(_array[i] != _valueToFindAndRemove)
                auxArray.push(_array[i]);
        }

        return auxArray;
    }

    function transitionToAuctionFailed() fue_construido 
        internal
        stateIs(AuctionState.Started)
    {
        auctionState = AuctionState.Failed;
        closeTime = time;
        //emit AuctionFailed(closeTime, bidders.length);
    }

    function isSenderContract() fue_construido  internal view returns (bool isContract) {
        uint32 size = 0;
        address sender = msg.sender;
        // solium-disable-next-line security/no-inline-assembly
        /* assembly { */
        /*     size := extcodesize(sender) */
        /* } */
        return (size > 0);
    }

    function t() fue_construido  public {
        time = time + 1;
    }


	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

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

	function consulta_5() consulta public payable {
		// (DepositPending) ---bid--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		bid();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (DepositPending) ---startAuction--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (DepositPending) ---startAuction--> (Started)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Started));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (DepositPending) ---startAuction--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (DepositPending) ---startAuction--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (DepositPending) ---startAuction--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (DepositPending) ---startAuction--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		startAuction();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (DepositPending) ---depositBids--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (DepositPending) ---depositBids--> (Started)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Started));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (DepositPending) ---depositBids--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (DepositPending) ---depositBids--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (DepositPending) ---depositBids--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (DepositPending) ---depositBids--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		depositBids();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (DepositPending) ---closeAuction--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (DepositPending) ---closeAuction--> (Started)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Started));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (DepositPending) ---closeAuction--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (DepositPending) ---closeAuction--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (DepositPending) ---closeAuction--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (DepositPending) ---closeAuction--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		closeAuction();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 23
	}

	function consulta_24(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 24
	}

	function consulta_25(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Started)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Started));  // Consulta 25
	}

	function consulta_26(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 26
	}

	function consulta_27(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Ended));  // Consulta 27
	}

	function consulta_28(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(auctionState == AuctionState.Failed));  // Consulta 28
	}

	function consulta_29(address[] memory addressesToWhitelist) consulta public {
		// (DepositPending) ---addToWhitelist--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		addToWhitelist(addressesToWhitelist);
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (DepositPending) ---withdrawA--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		withdrawA();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (DepositPending) ---withdrawA--> (Started)
		require(auctionState == AuctionState.DepositPending);
		withdrawA();
		assert(!(auctionState == AuctionState.Started));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (DepositPending) ---withdrawA--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		withdrawA();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (DepositPending) ---withdrawA--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		withdrawA();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (DepositPending) ---withdrawA--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		withdrawA();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (DepositPending) ---withdrawA--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		withdrawA();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (DepositPending) ---withdrawNoA--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		withdrawNoA();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (DepositPending) ---withdrawNoA--> (Started)
		require(auctionState == AuctionState.DepositPending);
		withdrawNoA();
		assert(!(auctionState == AuctionState.Started));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (DepositPending) ---withdrawNoA--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		withdrawNoA();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (DepositPending) ---withdrawNoA--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		withdrawNoA();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (DepositPending) ---withdrawNoA--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		withdrawNoA();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (DepositPending) ---withdrawNoA--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		withdrawNoA();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (DepositPending) ---withdrawAfterAuctionEnded--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionEnded();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (DepositPending) ---withdrawAfterAuctionEnded--> (Started)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionEnded();
		assert(!(auctionState == AuctionState.Started));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (DepositPending) ---withdrawAfterAuctionEnded--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionEnded();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (DepositPending) ---withdrawAfterAuctionEnded--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionEnded();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (DepositPending) ---withdrawAfterAuctionEnded--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionEnded();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (DepositPending) ---withdrawAfterAuctionEnded--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionEnded();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (DepositPending) ---withdrawAfterAuctionFailed--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionFailed();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (DepositPending) ---withdrawAfterAuctionFailed--> (Started)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionFailed();
		assert(!(auctionState == AuctionState.Started));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (DepositPending) ---withdrawAfterAuctionFailed--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionFailed();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (DepositPending) ---withdrawAfterAuctionFailed--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionFailed();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (DepositPending) ---withdrawAfterAuctionFailed--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionFailed();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (DepositPending) ---withdrawAfterAuctionFailed--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		withdrawAfterAuctionFailed();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (DepositPending) ---transitionToDepositPending--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		transitionToDepositPending();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (DepositPending) ---transitionToDepositPending--> (Started)
		require(auctionState == AuctionState.DepositPending);
		transitionToDepositPending();
		assert(!(auctionState == AuctionState.Started));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (DepositPending) ---transitionToDepositPending--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		transitionToDepositPending();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (DepositPending) ---transitionToDepositPending--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		transitionToDepositPending();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (DepositPending) ---transitionToDepositPending--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		transitionToDepositPending();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (DepositPending) ---transitionToDepositPending--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		transitionToDepositPending();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 59
	}

	function consulta_60(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (DepositPending) ---remove--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		remove(_valueToFindAndRemove, _array);
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 60
	}

	function consulta_61(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (DepositPending) ---remove--> (Started)
		require(auctionState == AuctionState.DepositPending);
		remove(_valueToFindAndRemove, _array);
		assert(!(auctionState == AuctionState.Started));  // Consulta 61
	}

	function consulta_62(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (DepositPending) ---remove--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		remove(_valueToFindAndRemove, _array);
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 62
	}

	function consulta_63(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (DepositPending) ---remove--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		remove(_valueToFindAndRemove, _array);
		assert(!(auctionState == AuctionState.Ended));  // Consulta 63
	}

	function consulta_64(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (DepositPending) ---remove--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		remove(_valueToFindAndRemove, _array);
		assert(!(auctionState == AuctionState.Failed));  // Consulta 64
	}

	function consulta_65(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (DepositPending) ---remove--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		remove(_valueToFindAndRemove, _array);
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 65
	}

	function consulta_66() consulta public {
		// (DepositPending) ---transitionToAuctionFailed--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		transitionToAuctionFailed();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 66
	}

	function consulta_67() consulta public {
		// (DepositPending) ---transitionToAuctionFailed--> (Started)
		require(auctionState == AuctionState.DepositPending);
		transitionToAuctionFailed();
		assert(!(auctionState == AuctionState.Started));  // Consulta 67
	}

	function consulta_68() consulta public {
		// (DepositPending) ---transitionToAuctionFailed--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		transitionToAuctionFailed();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 68
	}

	function consulta_69() consulta public {
		// (DepositPending) ---transitionToAuctionFailed--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		transitionToAuctionFailed();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 69
	}

	function consulta_70() consulta public {
		// (DepositPending) ---transitionToAuctionFailed--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		transitionToAuctionFailed();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 70
	}

	function consulta_71() consulta public {
		// (DepositPending) ---transitionToAuctionFailed--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		transitionToAuctionFailed();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 71
	}

	function consulta_72() consulta public {
		// (DepositPending) ---t--> (Deployed)
		require(auctionState == AuctionState.DepositPending);
		t();
		assert(!(auctionState == AuctionState.Deployed));  // Consulta 72
	}

	function consulta_73() consulta public {
		// (DepositPending) ---t--> (Started)
		require(auctionState == AuctionState.DepositPending);
		t();
		assert(!(auctionState == AuctionState.Started));  // Consulta 73
	}

	function consulta_74() consulta public {
		// (DepositPending) ---t--> (DepositPending)
		require(auctionState == AuctionState.DepositPending);
		t();
		assert(!(auctionState == AuctionState.DepositPending));  // Consulta 74
	}

	function consulta_75() consulta public {
		// (DepositPending) ---t--> (Ended)
		require(auctionState == AuctionState.DepositPending);
		t();
		assert(!(auctionState == AuctionState.Ended));  // Consulta 75
	}

	function consulta_76() consulta public {
		// (DepositPending) ---t--> (Failed)
		require(auctionState == AuctionState.DepositPending);
		t();
		assert(!(auctionState == AuctionState.Failed));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (DepositPending) ---t--> (complemento)
		require(auctionState == AuctionState.DepositPending);
		t();
		assert(!(0 + ((auctionState == AuctionState.Deployed)?1:0) + ((auctionState == AuctionState.Started)?1:0) + ((auctionState == AuctionState.DepositPending)?1:0) + ((auctionState == AuctionState.Ended)?1:0) + ((auctionState == AuctionState.Failed)?1:0) == 0));  // Consulta 77
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
