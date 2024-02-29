contract Ownable {
	address public owner;
	
	constructor() {
		owner = msg.sender;
	}
	
	modifier onlyOwner() {
		require(msg.sender == owner, "The function can only be called by the owner");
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
		require(msg.sender == depositorsProxy, "Only the depositorsProxy can call this function.");
		_;
	}
	
	function init(
		uint _releaseTimestamp,
		address _slasher,
		address _depositorsProxy
	) external onlyOwner {
		require(!initialized, "The contract is already initialised.");
		require(_releaseTimestamp > block.timestamp, "The release timestamp must be in the future");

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
		require(canWithdraw[_depositor] == false, "can only register Depositor once");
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
		override public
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
	
	event BidSubmitted(address bidder, uint bidValue, uint slotPrice, uint timestamp);
	event AddressWhitelisted(address whitelistedAddress);
	event AuctionDeployed(
		uint startPrice,
		uint auctionDurationInDays,
		uint minimalNumberOfParticipants,
		uint maximalNumberOfParticipants
	);
	event AuctionStarted(uint startTime);
	event AuctionDepositPending(uint closeTime, uint lowestSlotPrice, uint totalParticipants);
	event AuctionEnded(uint closeTime, uint lowestSlotPrice, uint totalParticipants);
	event AuctionFailed(uint closeTime, uint numberOfBidders);
	
	enum AuctionState {Deployed, Started, DepositPending, Ended, Failed}
	
	modifier stateIs(AuctionState state) {
		require(auctionState == state, "Auction is not in the proper state for desired action.");
		_;
	}
	
	constructor (uint _startPriceInWei, uint _auctionDurationInDays, uint _minimalNumberOfParticipants, uint _maximalNumberOfParticipants, DepositLocker _depositLocker) {		
		if (false) { revert(); }
		require(_auctionDurationInDays > 0, "Duration of auction must be greater than 0");
		require(_auctionDurationInDays < 100 * 365, "Duration of auction must be less than 100 years");
		require(_minimalNumberOfParticipants > 0, "Minimal number of participants must be greater than 0");
		require(_maximalNumberOfParticipants > 0, "Number of participants must be greater than 0");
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
	
	function bid() public payable {
		require(auctionState == AuctionState.Started);
		require(block.timestamp > startTime, "It is too early to bid.");
		require(
			block.timestamp <= startTime + auctionDurationInDays * 1 days,
			"Auction has already ended."
		);
		require(
			bidders.length < maximalNumberOfParticipants,
			"The limit of participants has already been reached."
		);
		uint slotPrice = currentPrice();
		require(
			msg.value >= slotPrice,
			"Not enough ether was provided for bidding."
		);
		if (false) { revert(); }
		require(whitelist[msg.sender], "The sender is not whitelisted.");
		require(!isSenderContrac_t(), "The sender cannot be a contrac_t.");
		require(bids[msg.sender] == 0, "The sender has already bid.");
		
		bids[msg.sender] = msg.value;
		bidders.push(msg.sender);
		if (slotPrice < lowestSlotPrice) {
			lowestSlotPrice = slotPrice;
		}
		
		depositLocker.registerDepositor(msg.sender);
		emit BidSubmitted(msg.sender, msg.value, slotPrice, block.timestamp);
		
		if (bidders.length == maximalNumberOfParticipants) {
			transitionToDepositPending();
		}
	}
	
	function startAuction() public onlyOwner {
		require(auctionState == AuctionState.Deployed);
		require(depositLocker.initialized(), "The deposit locker contrac_t is not initialized");
		
		auctionState = AuctionState.Started;
		startTime = block.timestamp;
		
		emit AuctionStarted(block.timestamp);
	}
	
	function depositBids() public {
		require(auctionState == AuctionState.DepositPending);
		auctionState = AuctionState.Ended;
		depositLocker.deposit{value: lowestSlotPrice * bidders.length}(
			lowestSlotPrice
		);
		emit AuctionEnded(closeTime, lowestSlotPrice, bidders.length);
	}
	
	function closeAuction() public {
		require(auctionState == AuctionState.Started);
		require(
			block.timestamp > startTime + auctionDurationInDays * 1 days,
			"The auction cannot be closed this early."
		);
		require(bidders.length < maximalNumberOfParticipants);
		
		if (bidders.length >= minimalNumberOfParticipants) {
			transitionToDepositPending();
		} else {
			transitionToAuctionFailed();
		}
	}
	
	function addToWhitelist(address[] memory addressesToWhitelist) public onlyOwner {
		require(auctionState == AuctionState.Deployed);
		for (uint32 i = 0; i < addressesToWhitelist.length; i++) {
			whitelist[addressesToWhitelist[i]] = true;
			emit AddressWhitelisted(addressesToWhitelist[i]);
		}
	}
	
	function withdraw() public {
		require(auctionState == AuctionState.Ended || auctionState == AuctionState.Failed,
			"You cannot withdraw before the auction is ended or it failed.");
		
		if (auctionState == AuctionState.Ended) {
			withdrawAfterAuctionEnded();
		} else if (auctionState == AuctionState.Failed) {
			withdrawAfterAuctionFailed();
		} else {
			require(false); // Should be unreachable
		}
	}
	
	function currentPrice() public view stateIs(AuctionState.Started) returns (uint) {
		require(auctionState == AuctionState.Started);
		require(block.timestamp >= startTime);
		uint secondsSinceStart = (block.timestamp - startTime);
		return priceAtElapsedTime(secondsSinceStart);
	}
	
	function priceAtElapsedTime(uint secondsSinceStart) public view returns (uint) {
		// To prevent overflows
		require(secondsSinceStart < 100 * 365 days, "Times longer than 100 years are not supported.");
		
		uint msSinceStart = 1000 * secondsSinceStart;
		uint relativeAuctionTime = msSinceStart / auctionDurationInDays;
		uint decayDivisor = 746571428571;
		uint decay = relativeAuctionTime ** 3 / decayDivisor;
		uint price = startPrice *
			(1 + relativeAuctionTime) /
			(1 + relativeAuctionTime + decay);
		return price;
	}
	
	function withdrawAfterAuctionEnded() internal {
		require(auctionState == AuctionState.Ended);
		if (false) { revert(); }
		require(
			bids[msg.sender] > lowestSlotPrice,
			"The sender has nothing to withdraw."
		);
		
		uint valueToWithdraw = bids[msg.sender] - lowestSlotPrice;
		require(valueToWithdraw <= bids[msg.sender]);
		
		bids[msg.sender] = lowestSlotPrice;
		
		payable(msg.sender).transfer(valueToWithdraw);
	}
	
	function withdrawAfterAuctionFailed() internal {
		require(auctionState == AuctionState.Failed);
		if (false) { revert(); }
		require(bids[msg.sender] > 0, "The sender has nothing to withdraw.");
		
		uint valueToWithdraw = bids[msg.sender];
		
		bids[msg.sender] = 0;
		
		payable(msg.sender).transfer(valueToWithdraw);
	}
	
	function transitionToDepositPending() internal {
		require(auctionState == AuctionState.Started);
		auctionState = AuctionState.DepositPending;
		closeTime = block.timestamp;
		emit AuctionDepositPending(closeTime, lowestSlotPrice, bidders.length);
	}
	
	function transitionToAuctionFailed() internal {
		require(auctionState == AuctionState.Started);
		auctionState = AuctionState.Failed;
		closeTime = block.timestamp;
		emit AuctionFailed(closeTime, bidders.length);
	}
	
	function isSenderContrac_t() internal view returns (bool isContrac_t) {
		uint32 size;
		address sender = msg.sender;
		// solium-disable-next-line security/no-inline-assembly
		/* assembly { */
		/*	 size := extcodesize(sender) */
		/* } */
		return (size > 0);
	}
}

