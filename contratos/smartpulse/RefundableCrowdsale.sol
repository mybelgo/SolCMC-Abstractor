contract Secondary {
	address private _primary;
	
	event PrimaryTransferred(address recipient);
	
	constructor() {
		_primary = msg.sender;
		emit PrimaryTransferred(msg.sender);
	}
	
	modifier onlyPrimary() {
		require(msg.sender == _primary, "Secondary: caller is not the primary account");
		_;
	}
	
	function transferPrimary(address recipient) public onlyPrimary {
		require(recipient != address(0), "Secondary: new primary is the zero address");
		_primary = recipient;
		emit PrimaryTransferred(recipient);
	}
}


contract Escrow is Secondary {
	event Deposited(address indexed payee, uint256 weiAmount);
	event Withdrawn(address indexed payee, uint256 weiAmount);
	
	mapping(address => uint256) private _deposits;
	
	function depositsOf(address payee) public view returns (uint256) {
		return _deposits[payee];
	}
	
	function deposit(address payee)public payable onlyPrimary {
		uint256 amount = msg.value;
		_deposits[payee] += amount;
		emit Deposited(payee, amount);
	}
	
	function withdraw(address payable payee)public onlyPrimary {
		uint256 payment = _deposits[payee];
		_deposits[payee] = 0;
		payee.transfer(payment);
		emit Withdrawn(payee, payment);
	}
}


contract ConditionalEscrow is Escrow {
	function withdrawalAllowed(address payee) public view returns (bool);
	
	function withdraw(address payable payee) public {
		require(withdrawalAllowed(payee), "ConditionalEscrow: payee is not allowed to withdraw");
		super.withdraw(payee);
	}
}


contract RefundEscrow is ConditionalEscrow {
	enum State {Active, Refunding, Closed}
	State private _state;
	
	event RefundsClosed();
	event RefundsEnabled();
	
	address payable private _beneficiary;
	
	constructor(address payable beneficiary) {
		require(beneficiary != address(0), "RefundEscrow: beneficiary is the zero address");
		_beneficiary = beneficiary;
		_state = State.Active;
	}
	
	function deposit(address refundee) public payable {
		require(_state == State.Active, "RefundEscrow: can only deposit while active");
		super.deposit(refundee);
	}
	
	function close() public onlyPrimary {
		require(_state == State.Active, "RefundEscrow: can only close while active");
		_state = State.Closed;
		emit RefundsClosed();
	}
	
	function enableRefunds() public onlyPrimary {
		require(_state == State.Active, "RefundEscrow: can only enable refunds while active");
		_state = State.Refunding;
		emit RefundsEnabled();
	}
	
	function beneficiaryWithdraw() public {
		require(_state == State.Closed, "RefundEscrow: beneficiary can only withdraw while closed");
		_beneficiary.transfer(address(this).balance);
	}
	
	function withdrawalAllowed(address) public view returns (bool) {
		return _state == State.Refunding;
	}
}


interface IERC20 {
	function totalSupply() external view returns (uint256);
	
	function balanceOf(address account) external view returns (uint256);
	
	function transfer(address recipient, uint256 amount) external returns (bool);
	
	/**
	 * @dev Returns the remaining number of tokens that `spender` will be
	 * allowed to spend on behalf of `owner` through {transferFrom}. This is
	 * zero by default.
	 *
	 * This value changes when {approve} or {transferFrom} are called.
	 */
	function allowance(address owner, address spender) external view returns (uint256);

	/**
	 * @dev Sets `amount` as the allowance of `spender` over the caller's tokens.
	 *
	 * Returns a boolean value indicating whether the operation succeeded.
	 *
	 * IMPORTANT: Beware that changing an allowance with this method brings the risk
	 * that someone may use both the old and the new allowance by unfortunate
	 * transaction ordering. One possible solution to mitigate this race
	 * condition is to first reduce the spender's allowance to 0 and set the
	 * desired value afterwards:
	 * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
	 *
	 * Emits an {Approval} event.
	 */
	function approve(address spender, uint256 amount) external returns (bool);

	/**
	 * @dev Moves `amount` tokens from `sender` to `recipient` using the
	 * allowance mechanism. `amount` is then deducted from the caller's
	 * allowance.
	 *
	 * Returns a boolean value indicating whether the operation succeeded.
	 *
	 * Emits a {Transfer} event.
	 */
	function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);

	/**
	 * @dev Emitted when `value` tokens are moved from one account (`from`) to
	 * another (`to`).
	 *
	 * Note that `value` may be zero.
	 */
	event Transfer(address indexed from, address indexed to, uint256 value);

	/**
	 * @dev Emitted when the allowance of a `spender` for an `owner` is set by
	 * a call to {approve}. `value` is the new allowance.
	 */
	event Approval(address indexed owner, address indexed spender, uint256 value);
}


contract ReentrancyGuard {
	bool private _notEntered;
	
	constructor() {
		_notEntered = true;
	}
	
	modifier nonReentrant() {
		require(_notEntered, "ReentrancyGuard: reentrant call");
		_notEntered = false;
		_;
		_notEntered = true;
	}
}


contract Crowdsale is ReentrancyGuard {
	IERC20 private _token;
	
	address payable private _wallet;
	uint256 private _rate;
	uint256 private _weiRaised;
	
	event TokensPurchased(address indexed purchaser, address indexed beneficiary, uint256 value, uint256 amount);
	
	constructor(uint256 rate, address payable wallet, IERC20 token) {
		require(rate > 0, "Crowdsale: rate is 0");
		require(wallet != address(0), "Crowdsale: wallet is the zero address");
		require(address(token) != address(0), "Crowdsale: token is the zero address");
		
		_rate = rate;
		_wallet = wallet;
		_token = token;
	}
	
	function token() public view returns (IERC20) {
		return _token;
	}
	
	function wallet() public view returns (address payable) {
		return _wallet;
	}
	
	function rate() public view returns (uint256) {
		return _rate;
	}
	
	function weiRaised() public view returns (uint256) {
		return _weiRaised;
	}
	
	function buyTokens(address beneficiary) public nonReentrant payable {
		uint256 weiAmount = msg.value;
		_preValidatePurchase(beneficiary, weiAmount);
		uint256 tokens = _getTokenAmount(weiAmount);
		_weiRaised += weiAmount;
		_processPurchase(beneficiary, tokens);
		emit TokensPurchased(msg.sender, beneficiary, weiAmount, tokens);
		_updatePurchasingState(beneficiary, weiAmount);
		_forwardFunds();
		_postValidatePurchase(beneficiary, weiAmount);
	}

	function _preValidatePurchase(address beneficiary, uint256 weiAmount)internal view {
		require(beneficiary != address(0), "Crowdsale: beneficiary is the zero address");
		require(weiAmount != 0, "Crowdsale: weiAmount is 0");
	}

	function _postValidatePurchase(address beneficiary, uint256 weiAmount) internal view {}

	function _deliverTokens(address beneficiary, uint256 tokenAmount) internal {
		require(_token.transfer(beneficiary, tokenAmount));
	}

	function _processPurchase(address beneficiary, uint256 tokenAmount) internal {
		_deliverTokens(beneficiary, tokenAmount);
	}

	function _updatePurchasingState(address beneficiary, uint256 weiAmount) internal {}
	
	function _getTokenAmount(uint256 weiAmount) internal view returns (uint256) {
		return weiAmount * _rate;
	}
	
	function _forwardFunds()internal {
		_wallet.transfer(msg.value);
	}
}


contract TimedCrowdsale is Crowdsale {
	uint256 private _openingTime;
	uint256 private _closingTime;

	event TimedCrowdsaleExtended(uint256 prevClosingTime, uint256 newClosingTime);
	
	modifier onlyWhileOpen {
		require(isOpen(), "TimedCrowdsale: not open");
		_;
	}
	
	constructor(uint256 openingTime, uint256 closingTime) {
		require(openingTime >= block.timestamp, "TimedCrowdsale: opening time is before current time");
		require(closingTime > openingTime, "TimedCrowdsale: opening time is not before closing time");
		_openingTime = openingTime;
		_closingTime = closingTime;
	}
	
	function isOpen() public view returns (bool) {
		return block.timestamp >= _openingTime && block.timestamp <= _closingTime;
	}
	
	function hasClosed() public view returns (bool) {
		return block.timestamp > _closingTime;
	}
	
	function _preValidatePurchase(address beneficiary, uint256 weiAmount) internal onlyWhileOpen view {
		super._preValidatePurchase(beneficiary, weiAmount);
	}
	
	function _extendTime(uint256 newClosingTime) internal {
		require(!hasClosed(), "TimedCrowdsale: already closed");
		require(newClosingTime > _closingTime, "TimedCrowdsale: new closing time is before current closing time");
		emit TimedCrowdsaleExtended(_closingTime, newClosingTime);
		_closingTime = newClosingTime;
	}
}


contract FinalizableCrowdsale is TimedCrowdsale {
	bool private _finalized;
	
	event CrowdsaleFinalized();
	
	constructor() {
		_finalized = false;
	}
	
	function finalized() public view returns (bool) {
		return _finalized;
	}
	
	function finalize() public {
		require(!_finalized, "FinalizableCrowdsale: already finalized");
		require(hasClosed(), "FinalizableCrowdsale: not closed");
		_finalized = true;
		_finalization();
		emit CrowdsaleFinalized();
	}
	
	function _finalization()internal {}
}


contract RefundableCrowdsale is FinalizableCrowdsale {
	uint256 private _goal;
	
	RefundEscrow private _escrow;
	
	constructor(uint256 goal) {
		if (goal == 0) { revert("RefundableCrowdsale: goal is 0"); }
		_escrow = new RefundEscrow(wallet());
		_goal = goal;
	}
	
	function goal() public view returns (uint256) {
		return _goal;
	}

	function claimRefund(address payable refundee) public {
		require(finalized(), "RefundableCrowdsale: not finalized");
		require(!goalReached(), "RefundableCrowdsale: goal reached");
		_escrow.withdraw(refundee);
	}

	function goalReached() public view returns (bool) {
		return weiRaised() >= _goal;
	}

	function _finalization() internal {
		if (goalReached()) {
			_escrow.close();
			_escrow.beneficiaryWithdraw();
		} else {
			_escrow.enableRefunds();
		}

		super._finalization();
	}

	function _forwardFunds() internal {
		_escrow.deposit{value :msg.value}(msg.sender);
	}
}

