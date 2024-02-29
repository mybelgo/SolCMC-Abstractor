contract SimpleAuction {
	uint public auctionStart;
	uint public biddingTime;
	address payable beneficiary;
	address public highestBidder;
	uint public highestBid;
	mapping(address => uint) pendingReturns;
	bool ended;
	
	event HighestBidIncreased(address bidder, uint amount);
	event AuctionEnded(address winner, uint amount);
	
	
	constructor() {
		beneficiary = payable(address(0xb23397f97715118532c8c1207F5678Ed4FbaEA6c));
		auctionStart = block.timestamp;
		biddingTime = 2587587;
	}
	
	
	function bid() public payable {
		require(block.timestamp <= auctionEndTime());
		
		if (msg.value <= highestBid) { revert(); }
		
		if (highestBidder != address(0x0)) {
			pendingReturns[highestBidder] += highestBid;
		}
		highestBidder = msg.sender;
		highestBid = msg.value;
		emit HighestBidIncreased(msg.sender, msg.value);
	}
	
	
	function withdraw() public returns (bool) {
		uint amount = pendingReturns[msg.sender];
		if (amount > 0) {
			pendingReturns[msg.sender] = 0;
			if (!payable(msg.sender).send(amount)) {
				pendingReturns[msg.sender] = amount;
				return false;
			}
		}
		return true;
	}
	
	
	function auctionEnd() public {
		require(block.timestamp >= auctionEndTime());
		require(!ended);
		
		ended = true;
		emit AuctionEnded(highestBidder, highestBid);
		beneficiary.transfer(highestBid);
	}
	
	
	function auctionEndTime() public view returns (uint256) {
		return auctionStart + biddingTime;
	}
}
