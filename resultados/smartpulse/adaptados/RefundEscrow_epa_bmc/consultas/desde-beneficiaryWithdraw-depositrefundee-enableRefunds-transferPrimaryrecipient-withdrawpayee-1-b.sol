// 0xBdB39870D0bB20dF10913ACDFce100029e2715A4

/**
 *Submitted for verification at Etherscan.io on 2019-07-23
*/


// File: installed_contracts/openzeppelin-solidity/contracts/math/SafeMath.sol

pragma solidity 0.8.23;

/**
 * @title SafeMath
 * @dev Unsigned math operations with safety checks that revert on error
 */
library SafeMath {
    /**
     * @dev Multiplies two unsigned integers, reverts on overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-solidity/pull/522
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b);

        return c;
    }

    /**
     * @dev Integer division of two unsigned integers truncating the quotient, reverts on division by zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        // Solidity only automatically asserts when dividing by 0
        require(b > 0);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Subtracts two unsigned integers, reverts on overflow (i.e. if subtrahend is greater than minuend).
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        require(b <= a);
        uint256 c = a - b;

        return c;
    }

    /**
     * @dev Adds two unsigned integers, reverts on overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a);

        return c;
    }

    /**
     * @dev Divides two unsigned integers and returns the remainder (unsigned integer modulo),
     * reverts when dividing by zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        require(b != 0);
        return a % b;
    }
}

// File: installed_contracts/openzeppelin-solidity/contracts/ownership/Secondary.sol

pragma solidity 0.8.23;

/**
 * @title Secondary
 * @dev A Secondary contract can only be used by its primary account (the one that created it)
 */
abstract contract Secondary {
    address private _primary;

    event PrimaryTransferred(
        address recipient
    );

    /**
     * @dev Sets the primary account to the one that is creating the Secondary contract.
     */
    constructor () internal {
        _primary = msg.sender;
        emit PrimaryTransferred(_primary);
    }

    /**
     * @dev Reverts if called from any account other than the primary.
     */
    modifier onlyPrimary() {
        require(msg.sender == _primary);
        _;
    }

    /**
     * @return the address of the primary.
     */
    function primary() public view returns (address) {
        return _primary;
    }

    /**
     * @dev Transfers contract to a new primary.
     * @param recipient The address of new primary.
     */
    function transferPrimary(address recipient) public onlyPrimary {
        require(recipient != address(0));
        _primary = recipient;
        emit PrimaryTransferred(_primary);
    }
}

// File: installed_contracts/openzeppelin-solidity/contracts/payment/escrow/Escrow.sol

pragma solidity 0.8.23;



 /**
  * @title Escrow
  * @dev Base escrow contract, holds funds designated for a payee until they
  * withdraw them.
  * @dev Intended usage: This contract (and derived escrow contracts) should be a
  * standalone contract, that only interacts with the contract that instantiated
  * it. That way, it is guaranteed that all Ether will be handled according to
  * the Escrow rules, and there is no need to check for payable functions or
  * transfers in the inheritance tree. The contract that uses the escrow as its
  * payment method should be its primary, and provide public methods redirecting
  * to the escrow's deposit and withdraw.
  */
contract Escrow is Secondary {
    using SafeMath for uint256;

    event Deposited(address indexed payee, uint256 weiAmount);
    event Withdrawn(address indexed payee, uint256 weiAmount);

    mapping(address => uint256) private _deposits;

    function depositsOf(address payee) public view returns (uint256) {
        return _deposits[payee];
    }

    /**
     * @dev Stores the sent amount as credit to be withdrawn.
     * @param payee The destination address of the funds.
     */
    function deposit(address payee) public payable virtual onlyPrimary {
        uint256 amount = msg.value;
        _deposits[payee] = _deposits[payee].add(amount);

        emit Deposited(payee, amount);
    }

    /**
     * @dev Withdraw accumulated balance for a payee.
     * @param payee The address whose funds will be withdrawn and transferred to.
     */
    function withdraw(address payable payee) public virtual onlyPrimary {
        uint256 payment = _deposits[payee];

        _deposits[payee] = 0;

        payee.transfer(payment);

        emit Withdrawn(payee, payment);
    }
}

// File: installed_contracts/openzeppelin-solidity/contracts/payment/escrow/ConditionalEscrow.sol

pragma solidity 0.8.23;


/**
 * @title ConditionalEscrow
 * @dev Base abstract escrow to only allow withdrawal if a condition is met.
 * @dev Intended usage: See Escrow.sol. Same usage guidelines apply here.
 */
abstract contract ConditionalEscrow is Escrow {
    /**
     * @dev Returns whether an address is allowed to withdraw their funds. To be
     * implemented by derived contracts.
     * @param payee The destination address of the funds.
     */
    function withdrawalAllowed(address payee) public view virtual returns (bool);

    function withdraw(address payable payee) public override {
        require(withdrawalAllowed(payee));
        super.withdraw(payee);
    }
}

// File: installed_contracts/openzeppelin-solidity/contracts/payment/escrow/RefundEscrow.sol

pragma solidity 0.8.23;


/**
 * @title RefundEscrow
 * @dev Escrow that holds funds for a beneficiary, deposited from multiple
 * parties.
 * @dev Intended usage: See Escrow.sol. Same usage guidelines apply here.
 * @dev The primary account (that is, the contract that instantiates this
 * contract) may deposit, close the deposit period, and allow for either
 * withdrawal by the beneficiary, or refunds to the depositors. All interactions
 * with RefundEscrow will be made through the primary contract. See the
 * RefundableCrowdsale contract for an example of RefundEscrow’s use.
 */
contract RefundEscrow is ConditionalEscrow {
    enum State { Active, Refunding, Closed }

    event RefundsClosed();
    event RefundsEnabled();

    State private _state;
    address payable private _beneficiary;

    /**
     * @dev Constructor.
     * @param beneficiary The beneficiary of the deposits.
     */
    function _constructor_(address payable beneficiary) el_constructor public {
        require(beneficiary != address(0));
        _beneficiary = beneficiary;
        _state = State.Active;
    }

    /**
     * @return the current state of the escrow.
     */
    function state() fue_construido  public view returns (State) {
        return _state;
    }

    /**
     * @return the beneficiary of the escrow.
     */
    function beneficiary() fue_construido  public view returns (address) {
        return _beneficiary;
    }

    /**
     * @dev Stores funds that may later be refunded.
     * @param refundee The address funds will be sent to if a refund occurs.
     */
    function deposit(address refundee) fue_construido  public payable override {
        require(_state == State.Active);
        super.deposit(refundee);
    }

    /**
     * @dev Allows for the beneficiary to withdraw their funds, rejecting
     * further deposits.
     */
    function close() fue_construido  public onlyPrimary {
        require(_state == State.Active);
        _state = State.Closed;
        emit RefundsClosed();
    }

    /**
     * @dev Allows for refunds to take place, rejecting further deposits.
     */
    function enableRefunds() fue_construido  public onlyPrimary {
        require(_state == State.Active);
        _state = State.Refunding;
        emit RefundsEnabled();
    }

    /**
     * @dev Withdraws the beneficiary's funds.
     */
    function beneficiaryWithdraw() fue_construido  public {
        require(_state == State.Closed);
        _beneficiary.transfer(address(this).balance);
    }

    /**
     * @dev Returns whether refundees can withdraw their deposits (be refunded). The overridden function receives a
     * 'payee' argument, but we ignore it here since the condition is global, not per-payee.
     */
    function withdrawalAllowed(address) fue_construido  public view override returns (bool) {
        return _state == State.Refunding;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete _state; delete _beneficiary; _; }

	function consulta_0(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee)))));  // Consulta 0
	}

	function consulta_1(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 1
	}

	function consulta_2(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 2
	}

	function consulta_3(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 3
	}

	function consulta_4(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 4
	}

	function consulta_5(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 5
	}

	function consulta_6(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 6
	}

	function consulta_7(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 7
	}

	function consulta_8(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 8
	}

	function consulta_9(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 9
	}

	function consulta_10(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 10
	}

	function consulta_11(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 11
	}

	function consulta_12(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 12
	}

	function consulta_13(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 13
	}

	function consulta_14(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 14
	}

	function consulta_15(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 15
	}

	function consulta_16(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 16
	}

	function consulta_17(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 17
	}

	function consulta_18(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 18
	}

	function consulta_19(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 19
	}

	function consulta_20(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 20
	}

	function consulta_21(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 21
	}

	function consulta_22(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 22
	}

	function consulta_23(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 23
	}

	function consulta_24(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 24
	}

	function consulta_25(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 25
	}

	function consulta_26(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 26
	}

	function consulta_27(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 27
	}

	function consulta_28(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 28
	}

	function consulta_29(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 29
	}

	function consulta_30(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 30
	}

	function consulta_31(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 31
	}

	function consulta_32(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 32
	}

	function consulta_33(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 33
	}

	function consulta_34(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 34
	}

	function consulta_35(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 35
	}

	function consulta_36(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 36
	}

	function consulta_37(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 37
	}

	function consulta_38(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 38
	}

	function consulta_39(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 39
	}

	function consulta_40(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 40
	}

	function consulta_41(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 41
	}

	function consulta_42(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 42
	}

	function consulta_43(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 43
	}

	function consulta_44(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 44
	}

	function consulta_45(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 45
	}

	function consulta_46(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 46
	}

	function consulta_47(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 47
	}

	function consulta_48(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 48
	}

	function consulta_49(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 49
	}

	function consulta_50(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 50
	}

	function consulta_51(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 51
	}

	function consulta_52(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 52
	}

	function consulta_53(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 53
	}

	function consulta_54(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 54
	}

	function consulta_55(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 55
	}

	function consulta_56(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 56
	}

	function consulta_57(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 57
	}

	function consulta_58(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 58
	}

	function consulta_59(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (beneficiaryWithdraw())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 59
	}

	function consulta_60(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 60
	}

	function consulta_61(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 61
	}

	function consulta_62(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> (deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 62
	}

	function consulta_63(address refundee, address payable payee) consulta public payable {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---deposit--> ()
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		deposit(refundee);
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 63
	}

	function consulta_64(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee)))));  // Consulta 64
	}

	function consulta_65(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 65
	}

	function consulta_66(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 66
	}

	function consulta_67(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 67
	}

	function consulta_68(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 68
	}

	function consulta_69(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 69
	}

	function consulta_70(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 70
	}

	function consulta_71(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 71
	}

	function consulta_72(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 72
	}

	function consulta_73(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 73
	}

	function consulta_74(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 74
	}

	function consulta_75(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 75
	}

	function consulta_76(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 76
	}

	function consulta_77(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 77
	}

	function consulta_78(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 78
	}

	function consulta_79(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 79
	}

	function consulta_80(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 80
	}

	function consulta_81(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 81
	}

	function consulta_82(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 82
	}

	function consulta_83(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 83
	}

	function consulta_84(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 84
	}

	function consulta_85(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 85
	}

	function consulta_86(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 86
	}

	function consulta_87(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 87
	}

	function consulta_88(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 88
	}

	function consulta_89(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 89
	}

	function consulta_90(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 90
	}

	function consulta_91(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 91
	}

	function consulta_92(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 92
	}

	function consulta_93(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 93
	}

	function consulta_94(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 94
	}

	function consulta_95(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 95
	}

	function consulta_96(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 96
	}

	function consulta_97(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 97
	}

	function consulta_98(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 98
	}

	function consulta_99(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 99
	}

	function consulta_100(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 100
	}

	function consulta_101(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 101
	}

	function consulta_102(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 102
	}

	function consulta_103(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 103
	}

	function consulta_104(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 104
	}

	function consulta_105(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 105
	}

	function consulta_106(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 106
	}

	function consulta_107(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 107
	}

	function consulta_108(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 108
	}

	function consulta_109(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 109
	}

	function consulta_110(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 110
	}

	function consulta_111(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 111
	}

	function consulta_112(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 112
	}

	function consulta_113(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 113
	}

	function consulta_114(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 114
	}

	function consulta_115(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 115
	}

	function consulta_116(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 116
	}

	function consulta_117(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 117
	}

	function consulta_118(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 118
	}

	function consulta_119(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 119
	}

	function consulta_120(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 120
	}

	function consulta_121(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 121
	}

	function consulta_122(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 122
	}

	function consulta_123(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (beneficiaryWithdraw())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 123
	}

	function consulta_124(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 124
	}

	function consulta_125(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 125
	}

	function consulta_126(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> (deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 126
	}

	function consulta_127(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---enableRefunds--> ()
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		enableRefunds();
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 127
	}

	function consulta_128(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee)))));  // Consulta 128
	}

	function consulta_129(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 129
	}

	function consulta_130(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 130
	}

	function consulta_131(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 131
	}

	function consulta_132(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 132
	}

	function consulta_133(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 133
	}

	function consulta_134(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 134
	}

	function consulta_135(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 135
	}

	function consulta_136(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 136
	}

	function consulta_137(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 137
	}

	function consulta_138(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 138
	}

	function consulta_139(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 139
	}

	function consulta_140(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 140
	}

	function consulta_141(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 141
	}

	function consulta_142(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 142
	}

	function consulta_143(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 143
	}

	function consulta_144(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 144
	}

	function consulta_145(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 145
	}

	function consulta_146(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 146
	}

	function consulta_147(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 147
	}

	function consulta_148(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 148
	}

	function consulta_149(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 149
	}

	function consulta_150(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 150
	}

	function consulta_151(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 151
	}

	function consulta_152(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 152
	}

	function consulta_153(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 153
	}

	function consulta_154(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 154
	}

	function consulta_155(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 155
	}

	function consulta_156(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 156
	}

	function consulta_157(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 157
	}

	function consulta_158(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 158
	}

	function consulta_159(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 159
	}

	function consulta_160(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 160
	}

	function consulta_161(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 161
	}

	function consulta_162(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 162
	}

	function consulta_163(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 163
	}

	function consulta_164(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 164
	}

	function consulta_165(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 165
	}

	function consulta_166(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 166
	}

	function consulta_167(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 167
	}

	function consulta_168(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 168
	}

	function consulta_169(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 169
	}

	function consulta_170(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 170
	}

	function consulta_171(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 171
	}

	function consulta_172(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 172
	}

	function consulta_173(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 173
	}

	function consulta_174(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 174
	}

	function consulta_175(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 175
	}

	function consulta_176(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 176
	}

	function consulta_177(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 177
	}

	function consulta_178(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 178
	}

	function consulta_179(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 179
	}

	function consulta_180(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 180
	}

	function consulta_181(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 181
	}

	function consulta_182(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 182
	}

	function consulta_183(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 183
	}

	function consulta_184(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 184
	}

	function consulta_185(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 185
	}

	function consulta_186(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 186
	}

	function consulta_187(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (beneficiaryWithdraw())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 187
	}

	function consulta_188(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 188
	}

	function consulta_189(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 189
	}

	function consulta_190(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> (deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 190
	}

	function consulta_191(address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---beneficiaryWithdraw--> ()
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		beneficiaryWithdraw();
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 191
	}

	function consulta_192(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino)))));  // Consulta 192
	}

	function consulta_193(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 193
	}

	function consulta_194(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 194
	}

	function consulta_195(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 195
	}

	function consulta_196(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 196
	}

	function consulta_197(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 197
	}

	function consulta_198(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 198
	}

	function consulta_199(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 199
	}

	function consulta_200(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 200
	}

	function consulta_201(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 201
	}

	function consulta_202(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 202
	}

	function consulta_203(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 203
	}

	function consulta_204(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 204
	}

	function consulta_205(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 205
	}

	function consulta_206(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 206
	}

	function consulta_207(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 207
	}

	function consulta_208(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 208
	}

	function consulta_209(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 209
	}

	function consulta_210(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 210
	}

	function consulta_211(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 211
	}

	function consulta_212(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 212
	}

	function consulta_213(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 213
	}

	function consulta_214(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 214
	}

	function consulta_215(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 215
	}

	function consulta_216(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 216
	}

	function consulta_217(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 217
	}

	function consulta_218(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 218
	}

	function consulta_219(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 219
	}

	function consulta_220(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 220
	}

	function consulta_221(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 221
	}

	function consulta_222(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 222
	}

	function consulta_223(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 223
	}

	function consulta_224(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 224
	}

	function consulta_225(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 225
	}

	function consulta_226(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 226
	}

	function consulta_227(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 227
	}

	function consulta_228(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 228
	}

	function consulta_229(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 229
	}

	function consulta_230(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 230
	}

	function consulta_231(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 231
	}

	function consulta_232(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 232
	}

	function consulta_233(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 233
	}

	function consulta_234(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 234
	}

	function consulta_235(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 235
	}

	function consulta_236(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 236
	}

	function consulta_237(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 237
	}

	function consulta_238(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 238
	}

	function consulta_239(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 239
	}

	function consulta_240(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 240
	}

	function consulta_241(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 241
	}

	function consulta_242(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 242
	}

	function consulta_243(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 243
	}

	function consulta_244(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 244
	}

	function consulta_245(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 245
	}

	function consulta_246(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 246
	}

	function consulta_247(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 247
	}

	function consulta_248(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 248
	}

	function consulta_249(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 249
	}

	function consulta_250(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 250
	}

	function consulta_251(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 251
	}

	function consulta_252(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 252
	}

	function consulta_253(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 253
	}

	function consulta_254(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 254
	}

	function consulta_255(address payable payee, address payable payee_destino) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---withdraw--> ()
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 255
	}

	function consulta_256(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee)))));  // Consulta 256
	}

	function consulta_257(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 257
	}

	function consulta_258(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 258
	}

	function consulta_259(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 259
	}

	function consulta_260(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 260
	}

	function consulta_261(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 261
	}

	function consulta_262(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 262
	}

	function consulta_263(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 263
	}

	function consulta_264(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 264
	}

	function consulta_265(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 265
	}

	function consulta_266(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 266
	}

	function consulta_267(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 267
	}

	function consulta_268(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 268
	}

	function consulta_269(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 269
	}

	function consulta_270(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 270
	}

	function consulta_271(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 271
	}

	function consulta_272(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 272
	}

	function consulta_273(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 273
	}

	function consulta_274(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 274
	}

	function consulta_275(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 275
	}

	function consulta_276(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 276
	}

	function consulta_277(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 277
	}

	function consulta_278(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 278
	}

	function consulta_279(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 279
	}

	function consulta_280(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 280
	}

	function consulta_281(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 281
	}

	function consulta_282(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 282
	}

	function consulta_283(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 283
	}

	function consulta_284(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 284
	}

	function consulta_285(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 285
	}

	function consulta_286(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 286
	}

	function consulta_287(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 287
	}

	function consulta_288(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 288
	}

	function consulta_289(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 289
	}

	function consulta_290(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 290
	}

	function consulta_291(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 291
	}

	function consulta_292(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 292
	}

	function consulta_293(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 293
	}

	function consulta_294(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 294
	}

	function consulta_295(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 295
	}

	function consulta_296(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 296
	}

	function consulta_297(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 297
	}

	function consulta_298(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (transferPrimary(recipient)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 298
	}

	function consulta_299(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 299
	}

	function consulta_300(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 300
	}

	function consulta_301(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 301
	}

	function consulta_302(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 302
	}

	function consulta_303(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 303
	}

	function consulta_304(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 304
	}

	function consulta_305(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 305
	}

	function consulta_306(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 306
	}

	function consulta_307(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 307
	}

	function consulta_308(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 308
	}

	function consulta_309(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 309
	}

	function consulta_310(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 310
	}

	function consulta_311(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 311
	}

	function consulta_312(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 312
	}

	function consulta_313(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (transferPrimary(recipient))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 313
	}

	function consulta_314(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (withdraw(payee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 314
	}

	function consulta_315(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 315
	}

	function consulta_316(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 316
	}

	function consulta_317(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close())
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 317
	}

	function consulta_318(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee))
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 318
	}

	function consulta_319(address recipient, address payable payee) consulta public {
		// (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> ()
		require((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 319
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
