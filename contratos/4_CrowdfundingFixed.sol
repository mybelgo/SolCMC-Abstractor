contract Crowdfunding {
	address payable owner;
	uint max_block;
	uint goal;
	mapping (address => uint) backers;
	bool funded = false;

	constructor(address payable _owner, uint _max_block, uint _goal) public {
		owner = _owner;
		max_block = _max_block;
		goal = _goal;
	}
	
	function Donate() public payable {
		require(max_block >= block.number);
		
		if (backers[msg.sender] != 0) { revert(); }
		backers[msg.sender] = msg.value;
	}
	
	function GetFunds() public {
		require(max_block < block.number);
		require(goal <= address(this).balance);
		
		if (msg.sender != owner) { revert(); }
		funded = true;
		owner.transfer(address(this).balance);
	}
	
	function Claim() public {
		require(max_block < block.number);
		require(goal > address(this).balance);
		require(!funded);
		
		if (backers[msg.sender] == 0) { revert(); }
		uint val = backers[msg.sender];
		backers[msg.sender] = 0;
		payable(msg.sender).transfer(val);
	}
}

