contract Ownable {
	address public owner;
	
	event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
	
	constructor() {
		owner = msg.sender;
	}
	
	modifier onlyOwner() {
		require(msg.sender == owner);
		_;
	}
	
	function transferOwnership(address newOwner) public onlyOwner {
		require(newOwner != address(0));
		emit OwnershipTransferred(owner, newOwner);
		owner = newOwner;
	}
}

contract EscrowVault is Ownable {
	enum State {Active, Refunding, GoalReached, Closed}
	State public state;
	
	mapping (address => uint256) public deposited;
	address payable public beneficiary;
	address public superOwner;
	
	event GoalReached();
	event RefundsEnabled();
	event Refunded(address indexed beneficiary, uint256 weiAmount);
	event Withdrawal(uint256 weiAmount);
	event Close();
	
	
	constructor(address _superOwner, address payable _beneficiary) {
		if (_beneficiary == address(0) || _superOwner != address(0)) { revert(); }
		
		beneficiary = _beneficiary;
		superOwner = _superOwner;
		state = State.Active;
	}
	
	
	function deposit(address investor) onlyOwner public payable {
		require(state == State.Active || state == State.GoalReached);
		
		deposited[investor] += msg.value;
	}
	
	
	function setGoalReached() onlyOwner public {
		require(state == State.Active);
		
		state = State.GoalReached;
		emit GoalReached();
	}
	
	
	function withdraw(uint256 _amount) public {
		require(state == State.GoalReached);
		
		if (_amount == 0) { revert(); }
		if (msg.sender != superOwner) { revert(); }
		if (_amount > address(this).balance) { revert(); }
		
		beneficiary.transfer(_amount);
		emit Withdrawal(_amount);
	}
	
	
	function withdrawAll() onlyOwner public {
		require(state == State.GoalReached);
		
		uint256 balance = address(this).balance;
		emit Withdrawal(balance);
		beneficiary.transfer(balance);
	}
	
	
	function close() onlyOwner public {
		require (state == State.GoalReached);
		
		withdrawAll();
		state = State.Closed;
		emit Close();
	}
	
	
	function enableRefunds() onlyOwner public {
		require(state == State.Active);
		
		state = State.Refunding;
		emit RefundsEnabled();
	}
	
	
	function refund(address payable investor) public {
		require(state == State.Refunding);
		
		uint256 depositedValue = deposited[investor];
		deposited[investor] = 0;
		investor.transfer(depositedValue);
		emit Refunded(investor, depositedValue);
	}
}

