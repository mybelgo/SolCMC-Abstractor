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

	function consulta_0(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))));  // Consulta 0
	}

	function consulta_1(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)))));  // Consulta 1
	}

	function consulta_2(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 2
	}

	function consulta_3(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 3
	}

	function consulta_4(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 4
	}

	function consulta_5(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed))))));  // Consulta 5
	}

	function consulta_6(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 6
	}

	function consulta_7(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 7
	}

	function consulta_8(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 8
	}

	function consulta_9(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 9
	}

	function consulta_10(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)))));  // Consulta 10
	}

	function consulta_11(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 11
	}

	function consulta_12(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 12
	}

	function consulta_13(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 13
	}

	function consulta_14(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 14
	}

	function consulta_15(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 15
	}

	function consulta_16(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 16
	}

	function consulta_17(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 17
	}

	function consulta_18(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 18
	}

	function consulta_19(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 19
	}

	function consulta_20(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 20
	}

	function consulta_21(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 21
	}

	function consulta_22(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 22
	}

	function consulta_23(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 23
	}

	function consulta_24(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 24
	}

	function consulta_25(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 25
	}

	function consulta_26(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 26
	}

	function consulta_27(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 27
	}

	function consulta_28(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 28
	}

	function consulta_29(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (depositBids()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 29
	}

	function consulta_30(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 30
	}

	function consulta_31(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 31
	}

	function consulta_32(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 32
	}

	function consulta_33(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 33
	}

	function consulta_34(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 34
	}

	function consulta_35(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 35
	}

	function consulta_36(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 36
	}

	function consulta_37(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 37
	}

	function consulta_38(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 38
	}

	function consulta_39(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 39
	}

	function consulta_40(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 40
	}

	function consulta_41(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 41
	}

	function consulta_42(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 42
	}

	function consulta_43(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 43
	}

	function consulta_44(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-closeAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 44
	}

	function consulta_45(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (depositBids()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.DepositPending))) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 45
	}

	function consulta_46(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 46
	}

	function consulta_47(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 47
	}

	function consulta_48(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (startAuction()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 48
	}

	function consulta_49(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 49
	}

	function consulta_50(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 50
	}

	function consulta_51(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (depositBids()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 51
	}

	function consulta_52(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 52
	}

	function consulta_53(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-bid()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 53
	}

	function consulta_54(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-closeAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 54
	}

	function consulta_55(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 55
	}

	function consulta_56(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 56
	}

	function consulta_57(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (transferOwnership(newOwner)-withdraw())
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 57
	}

	function consulta_58(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (addToWhitelist(addressesToWhitelist)-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 58
	}

	function consulta_59(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (closeAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 59
	}

	function consulta_60(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (depositBids()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((auctionState == AuctionState.DepositPending))) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 60
	}

	function consulta_61(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (startAuction()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 61
	}

	function consulta_62(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (bid()-transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days)) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 62
	}

	function consulta_63(uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) consulta public {
		// (init) ---_constructor_--> (transferOwnership(newOwner))
		require(!construido);
		_constructor_(_startPriceInWei, _auctionDurationInDays, _minimalNumberOfParticipants, _maximalNumberOfParticipants, _depositLocker);
		assert(!((true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime) && (block_timestamp <= startTime + auctionDurationInDays * 1 days))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (block_timestamp > startTime + auctionDurationInDays * 1 days) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed)))));  // Consulta 63
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
