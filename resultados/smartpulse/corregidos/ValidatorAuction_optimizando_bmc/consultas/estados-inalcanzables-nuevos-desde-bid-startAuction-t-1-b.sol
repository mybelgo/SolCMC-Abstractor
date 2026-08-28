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

	function consulta_0(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A))));  // Consulta 0
	}

	function consulta_1(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)))));  // Consulta 1
	}

	function consulta_2(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 2
	}

	function consulta_3(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 3
	}

	function consulta_4(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 4
	}

	function consulta_5(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed))))));  // Consulta 5
	}

	function consulta_6(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 6
	}

	function consulta_7(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 7
	}

	function consulta_8(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 8
	}

	function consulta_9(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 9
	}

	function consulta_10(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 10
	}

	function consulta_11(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)))));  // Consulta 11
	}

	function consulta_12(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 12
	}

	function consulta_13(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 13
	}

	function consulta_14(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 14
	}

	function consulta_15(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 15
	}

	function consulta_16(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 16
	}

	function consulta_17(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 17
	}

	function consulta_18(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 18
	}

	function consulta_19(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 19
	}

	function consulta_20(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 20
	}

	function consulta_21(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 21
	}

	function consulta_22(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 22
	}

	function consulta_23(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-depositBids()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)))));  // Consulta 23
	}

	function consulta_24(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 24
	}

	function consulta_25(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 25
	}

	function consulta_26(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 26
	}

	function consulta_27(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 27
	}

	function consulta_28(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 28
	}

	function consulta_29(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 29
	}

	function consulta_30(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 30
	}

	function consulta_31(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 31
	}

	function consulta_32(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 32
	}

	function consulta_33(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 33
	}

	function consulta_34(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 34
	}

	function consulta_35(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 35
	}

	function consulta_36(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 36
	}

	function consulta_37(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 37
	}

	function consulta_38(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 38
	}

	function consulta_39(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 39
	}

	function consulta_40(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 40
	}

	function consulta_41(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 41
	}

	function consulta_42(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 42
	}

	function consulta_43(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 43
	}

	function consulta_44(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-closeAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 44
	}

	function consulta_45(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-depositBids()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 45
	}

	function consulta_46(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 46
	}

	function consulta_47(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 47
	}

	function consulta_48(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 48
	}

	function consulta_49(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 49
	}

	function consulta_50(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-startAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending))))));  // Consulta 50
	}

	function consulta_51(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 51
	}

	function consulta_52(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 52
	}

	function consulta_53(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 53
	}

	function consulta_54(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 54
	}

	function consulta_55(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-depositBids()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 55
	}

	function consulta_56(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-depositBids()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 56
	}

	function consulta_57(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 57
	}

	function consulta_58(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 58
	}

	function consulta_59(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 59
	}

	function consulta_60(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-closeAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 60
	}

	function consulta_61(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 61
	}

	function consulta_62(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 62
	}

	function consulta_63(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 63
	}

	function consulta_64(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 64
	}

	function consulta_65(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 65
	}

	function consulta_66(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 66
	}

	function consulta_67(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 67
	}

	function consulta_68(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 68
	}

	function consulta_69(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-t()-withdrawA()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())))));  // Consulta 69
	}

	function consulta_70(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 70
	}

	function consulta_71(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-bid()-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 71
	}

	function consulta_72(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 72
	}

	function consulta_73(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-closeAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 73
	}

	function consulta_74(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-depositBids()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 74
	}

	function consulta_75(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-depositBids()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((auctionState == AuctionState.DepositPending))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 75
	}

	function consulta_76(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-startAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 76
	}

	function consulta_77(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-startAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized())) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 77
	}

	function consulta_78(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-t()-withdrawNoA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 78
	}

	function consulta_79(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (addToWhitelist(addressesToWhitelist)-t()-withdrawA())
		require(true);
		assert(!((((auctionState == AuctionState.Deployed))) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 79
	}

	function consulta_80(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 80
	}

	function consulta_81(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (closeAuction()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 81
	}

	function consulta_82(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-t()-withdrawNoA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)))));  // Consulta 82
	}

	function consulta_83(address[] memory addressesToWhitelist) consulta public {
		// (⊤) -----> (bid()-t()-withdrawA())
		require(true);
		assert(!((((((bidders.length < maximalNumberOfParticipants) && ((time - startTime) < (100 * 365) && time >= startTime && time <= (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime) && (time <= startTime + auctionDurationInDays)) && (true || true) && (((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && hasA))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed))) && (biddersArray.length > 0 && hasA && msg.sender == A)) && (!(((auctionState == AuctionState.Deployed)))) && (!(((((bidders.length < maximalNumberOfParticipants) && (time > (startTime + auctionDurationInDays * 1)) && auctionState == AuctionState.Started))) && (time > startTime + auctionDurationInDays) && (bidders.length < maximalNumberOfParticipants))) && (!(((auctionState == AuctionState.DepositPending)))) && (!(((depositLocker.initialized() && auctionState == AuctionState.Deployed)) && (depositLocker.initialized()))) && (!(((((auctionState == AuctionState.Ended || auctionState == AuctionState.Failed) && biddersArray.length > 0 && (!hasA || biddersArray.length > 1)))) && (((auctionState == AuctionState.Ended ||                 auctionState == AuctionState.Failed) && bids[msg.sender] > 0)) && (biddersArray.length > 0 && (!hasA || biddersArray.length > 1)  && msg.sender != A)))));  // Consulta 83
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
