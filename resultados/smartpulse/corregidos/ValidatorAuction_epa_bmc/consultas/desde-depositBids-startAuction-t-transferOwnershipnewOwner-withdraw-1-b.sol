// https://github.com/j-godoy/PASCo/blob/main/Contracts/ValidatorAuction.sol

/**
 *Submitted for verification at Etherscan.io on 2019-10-02
*/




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

    mapping(address => uint) public canWithdraw;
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
            canWithdraw[_depositor] == 0,
            "can only register Depositor once"
        );
        canWithdraw[_depositor] = 1;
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
        require(canWithdraw[msg.sender] == 1, "cannot withdraw from sender");

        canWithdraw[msg.sender] = 0;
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
        require(canWithdraw[_depositorToBeSlashed] == 1, "cannot slash address");
        canWithdraw[_depositorToBeSlashed] = 0;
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
    uint countWhitelist;
    mapping(address => uint) public bids;
    uint countBidders;
    uint biddersTotal;
    uint count;
    uint public startTime;
    uint public closeTime;
    uint public lowestSlotPrice;

    // event BidSubmitted(
    //     address bidder,
    //     uint bidValue,
    //     uint slotPrice,
    //     uint timestamp
    // );
    // event AddressWhitelisted(address whitelistedAddress);
    // event AuctionDeployed(
    //     uint startPrice,
    //     uint auctionDurationInDays,
    //     uint minimalNumberOfParticipants,
    //     uint maximalNumberOfParticipants
    // );
    // event AuctionStarted(uint startTime);
    // event AuctionDepositPending(
    //     uint closeTime,
    //     uint lowestSlotPrice,
    //     uint totalParticipants
    // );
    // event AuctionEnded(
    //     uint closeTime,
    //     uint lowestSlotPrice,
    //     uint totalParticipants
    // );
    // event AuctionFailed(uint closeTime, uint numberOfBidders);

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
        // address _A,
        uint _lowestPrice,
        uint dloker_releaseTimestamp,
        address dloker_slasher,
        address dloker_depositorsProxy,
        uint dloker_time
    ) el_constructor public {
		countWhitelist = 0;
		countBidders = 0;
		biddersTotal = 0;
		count = 0;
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
        //Deposit Locker init
        depositLocker.init(dloker_releaseTimestamp, dloker_slasher, dloker_depositorsProxy, dloker_time);

        t();
    }

    // receive() fue_construido  external payable stateIs(AuctionState.Started) {
    //     bid();
    // }

    function bid() fue_construido  public payable stateIs(AuctionState.Started) {
        require(time > startTime, "It is too early to bid.");
        require(
            time <= startTime + auctionDurationInDays,
            "Auction has already ended."
        );
        // uint slotPrice = 1; 
        uint slotPrice = currentPrice();// 
        require(
            msg.value >= slotPrice,
            "Not enough ether was provided for bidding."
        );
        require(whitelist[msg.sender], "The sender is not whitelisted.");
        // require(!isSenderContract(), "The sender cannot be a contract.");
        require(
            biddersTotal < maximalNumberOfParticipants,
            "The limit of participants has already been reached."
        );
        require(bids[msg.sender] == 0, "The sender has already bid.");

        bids[msg.sender] = msg.value;
        biddersTotal += 1;
        countBidders += 1;

        if (slotPrice < lowestSlotPrice) {
            lowestSlotPrice = slotPrice;
        }

        depositLocker.registerDepositor(msg.sender);
        //emit BidSubmitted(msg.sender, msg.value, slotPrice, now);

        if (biddersTotal == maximalNumberOfParticipants) {
            transitionToDepositPending();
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
        depositLocker.deposit{value: lowestSlotPrice * biddersTotal}(
            lowestSlotPrice
        );
        t();
        //emit AuctionEnded(closeTime, lowestSlotPrice, biddersTotal);
    }

    function closeAuction() fue_construido  public stateIs(AuctionState.Started) {
        require(
            time > startTime + auctionDurationInDays,
            "The auction cannot be closed this early."
        );
        require(biddersTotal < maximalNumberOfParticipants);

        if (biddersTotal >= minimalNumberOfParticipants) {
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
            if (whitelist[addressesToWhitelist[i]] == false) {
                countWhitelist += 1;
            }
            whitelist[addressesToWhitelist[i]] = true;
            //emit AddressWhitelisted(addressesToWhitelist[i]);
        }
        //whitelist[A] = true;
        t();
    }

    function withdraw() fue_construido  public {
        require(
            auctionState == AuctionState.Ended ||
                auctionState == AuctionState.Failed,
            "You cannot withdraw before the auction is ended or it failed."
        );
        require(countBidders > 0);

        if (auctionState == AuctionState.Ended) {
            withdrawAfterAuctionEnded();
        } else if (auctionState == AuctionState.Failed) {
            withdrawAfterAuctionFailed();
        } else {
            // require(false); // Should be unreachable
        }
         t();
    }


    function currentPrice() fue_construido 
        internal
        view
        stateIs(AuctionState.Started)
        returns (uint)
    {
        require(time >= startTime);
        uint secondsSinceStart = (time - startTime);
        return priceAtElapsedTime(secondsSinceStart);
    }

    function priceAtElapsedTime(uint secondsSinceStart) fue_construido 
        internal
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
        require(
            bids[msg.sender] > lowestSlotPrice,
            "The sender has nothing to withdraw."
        );

        uint valueToWithdraw = bids[msg.sender] - lowestSlotPrice;
        require(valueToWithdraw <= bids[msg.sender]);

        bids[msg.sender] = lowestSlotPrice;
        if (lowestSlotPrice == 0) {
           countBidders -= 1;
        }

        // msg.sender.transfer(valueToWithdraw);
    }

    function withdrawAfterAuctionFailed() fue_construido 
        internal
        stateIs(AuctionState.Failed)
    {
        require(bids[msg.sender] > 0, "The sender has nothing to withdraw.");

        uint valueToWithdraw = bids[msg.sender];
        bids[msg.sender] = 0;
        countBidders -= 1;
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
	modifier el_constructor { require(!construido); construido = true; delete auctionDurationInDays; delete startPrice; delete minimalNumberOfParticipants; delete maximalNumberOfParticipants; delete time; delete auctionState; delete depositLocker; delete countWhitelist; delete countBidders; delete biddersTotal; delete count; delete startTime; delete closeTime; delete lowestSlotPrice; delete owner; _; }

	function consulta_0(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---startAuction--> (closeAuction()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		startAuction();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 0
	}

	function consulta_1(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---startAuction--> (bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		startAuction();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 1
	}

	function consulta_2(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---startAuction--> (closeAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		startAuction();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 2
	}

	function consulta_3(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---startAuction--> (startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		startAuction();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 3
	}

	function consulta_4(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---startAuction--> (bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		startAuction();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 4
	}

	function consulta_5(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---startAuction--> (t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		startAuction();
		assert(!((true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 5
	}

	function consulta_6(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 6
	}

	function consulta_7(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 7
	}

	function consulta_8(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (closeAuction()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 8
	}

	function consulta_9(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)))));  // Consulta 9
	}

	function consulta_10(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 10
	}

	function consulta_11(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 11
	}

	function consulta_12(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 12
	}

	function consulta_13(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 13
	}

	function consulta_14(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (closeAuction()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 14
	}

	function consulta_15(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (depositBids()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 15
	}

	function consulta_16(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (addToWhitelist(addressesToWhitelist)-bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 16
	}

	function consulta_17(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 17
	}

	function consulta_18(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 18
	}

	function consulta_19(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (addToWhitelist(addressesToWhitelist)-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 19
	}

	function consulta_20(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (closeAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 20
	}

	function consulta_21(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (depositBids()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((auctionState == AuctionState.DepositPending))) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 21
	}

	function consulta_22(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 22
	}

	function consulta_23(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 23
	}

	function consulta_24(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---depositBids--> (t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		depositBids();
		assert(!((true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 24
	}

	function consulta_25(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 25
	}

	function consulta_26(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 26
	}

	function consulta_27(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 27
	}

	function consulta_28(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!((true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 28
	}

	function consulta_29(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 29
	}

	function consulta_30(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 30
	}

	function consulta_31(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---withdraw--> (t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		withdraw();
		assert(!((true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 31
	}

	function consulta_32(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 32
	}

	function consulta_33(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 33
	}

	function consulta_34(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (closeAuction()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 34
	}

	function consulta_35(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)))));  // Consulta 35
	}

	function consulta_36(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 36
	}

	function consulta_37(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 37
	}

	function consulta_38(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 38
	}

	function consulta_39(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 39
	}

	function consulta_40(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (closeAuction()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 40
	}

	function consulta_41(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (depositBids()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 41
	}

	function consulta_42(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (addToWhitelist(addressesToWhitelist)-bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 42
	}

	function consulta_43(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 43
	}

	function consulta_44(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 44
	}

	function consulta_45(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (addToWhitelist(addressesToWhitelist)-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 45
	}

	function consulta_46(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (closeAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 46
	}

	function consulta_47(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (depositBids()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((auctionState == AuctionState.DepositPending))) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 47
	}

	function consulta_48(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 48
	}

	function consulta_49(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 49
	}

	function consulta_50(address newOwner, address[] memory addressesToWhitelist) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---t--> (t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		t();
		assert(!((true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 50
	}

	function consulta_51(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 51
	}

	function consulta_52(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 52
	}

	function consulta_53(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants)))));  // Consulta 53
	}

	function consulta_54(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (bid()-startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 54
	}

	function consulta_55(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 55
	}

	function consulta_56(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (startAuction()-t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 56
	}

	function consulta_57(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 57
	}

	function consulta_58(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (depositBids()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 58
	}

	function consulta_59(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (addToWhitelist(addressesToWhitelist)-bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.Deployed))) && ((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 59
	}

	function consulta_60(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (bid()-startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 60
	}

	function consulta_61(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (t()-transferOwnership(newOwner)-withdraw())
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 61
	}

	function consulta_62(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (addToWhitelist(addressesToWhitelist)-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (true || true) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 62
	}

	function consulta_63(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (depositBids()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((auctionState == AuctionState.DepositPending))) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 63
	}

	function consulta_64(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (startAuction()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 64
	}

	function consulta_65(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (bid()-t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!(((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 65
	}

	function consulta_66(address newOwner, address[] memory addressesToWhitelist, address newOwner_destino) consulta public {
		// (depositBids()-startAuction()-t()-transferOwnership(newOwner)-withdraw()) ---transferOwnership--> (t()-transferOwnership(newOwner))
		require((((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (true || true) && (((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))));
		transferOwnership(newOwner);
		assert(!((true || true) && (true || true) && (!(((auctionState == AuctionState.Deployed)))) && (!((((countWhitelist > 0 && depositLocker.initialized() && !depositLocker.deposited() && (biddersTotal < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time > startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((biddersTotal < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (biddersTotal < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((countBidders > 0 && (auctionState == AuctionState.Ended || auctionState == AuctionState.Failed))) && (auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && (countBidders > 0)))));  // Consulta 66
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
