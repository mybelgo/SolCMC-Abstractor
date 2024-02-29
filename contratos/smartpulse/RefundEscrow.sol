contract Secondary {
	address private _primary;
	
	event PrimaryTransferred(address recipient);
	
	constructor() {
		_primary = msg.sender;
		emit PrimaryTransferred(_primary);
	}
	
	modifier onlyPrimary() {
		require(msg.sender == _primary);
		_;
	}
	
	function primary() public view returns (address) {
		return _primary;
	}
	
	function transferPrimary(address recipient) public onlyPrimary {
		require(recipient != address(0));
		_primary = recipient;
		emit PrimaryTransferred(_primary);
	}
}


contract Escrow is Secondary {
	event Deposited(address indexed payee, uint256 weiAmount);
	event Withdrawn(address indexed payee, uint256 weiAmount);
	
	mapping(address => uint256) private _deposits;
	
	function depositsOf(address payee) public view returns (uint256) {
		return _deposits[payee];
	}
	
	function deposit(address payee) virtual public payable onlyPrimary {
		uint256 amount = msg.value;
		_deposits[payee] += amount;
		emit Deposited(payee, amount);
	}
	
	function withdraw(address payable payee) virtual public onlyPrimary {
		uint256 payment = _deposits[payee];
		_deposits[payee] = 0;
		payee.transfer(payment);
		emit Withdrawn(payee, payment);
	}
}


abstract contract ConditionalEscrow is Escrow {
	function withdrawalAllowed(address payee) virtual public view returns (bool);
	
	function withdraw(address payable payee) virtual override public {
		require(withdrawalAllowed(payee));
		super.withdraw(payee);
	}
}


contract RefundEscrow is ConditionalEscrow {
	enum State {Active, Refunding, Closed}
	State private _state;
	
	address payable private _beneficiary;
	
	event RefundsClosed();
	event RefundsEnabled();
	
	constructor (address payable beneficiary) {
		require(beneficiary != address(0));
		_beneficiary = beneficiary;
		_state = State.Active;
	}
	
	function state() public view returns (State) {
		return _state;
	}
	
	function beneficiary() public view returns (address) {
		return _beneficiary;
	}
	
	function deposit(address refundee) override public payable {
		require(_state == State.Active);
		super.deposit(refundee);
	}
	
	function close() public onlyPrimary {
		require(_state == State.Active);
		_state = State.Closed;
		emit RefundsClosed();
	}

	function enableRefunds() public onlyPrimary {
		require(_state == State.Active);
		_state = State.Refunding;
		emit RefundsEnabled();
	}

	function beneficiaryWithdraw() public {
		require(_state == State.Closed);
		_beneficiary.transfer(address(this).balance);
	}

	function withdrawalAllowed(address) override public view returns (bool) {
		return _state == State.Refunding;
	}
	
	/**/
	function withdraw(address payable payee) override public {
		require(_state == State.Refunding);
		super.withdraw(payee);
	}
}

