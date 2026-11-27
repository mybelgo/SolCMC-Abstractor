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

	function consulta_0(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino)))));  // Consulta 0
	}

	function consulta_1(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 1
	}

	function consulta_2(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 2
	}

	function consulta_3(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 3
	}

	function consulta_4(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 4
	}

	function consulta_5(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 5
	}

	function consulta_6(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 6
	}

	function consulta_7(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 7
	}

	function consulta_8(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 8
	}

	function consulta_9(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 9
	}

	function consulta_10(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 10
	}

	function consulta_11(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 11
	}

	function consulta_12(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 12
	}

	function consulta_13(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 13
	}

	function consulta_14(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 14
	}

	function consulta_15(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 15
	}

	function consulta_16(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 16
	}

	function consulta_17(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 17
	}

	function consulta_18(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 18
	}

	function consulta_19(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 19
	}

	function consulta_20(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 20
	}

	function consulta_21(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 21
	}

	function consulta_22(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 22
	}

	function consulta_23(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 23
	}

	function consulta_24(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 24
	}

	function consulta_25(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 25
	}

	function consulta_26(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 26
	}

	function consulta_27(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 27
	}

	function consulta_28(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 28
	}

	function consulta_29(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 29
	}

	function consulta_30(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 30
	}

	function consulta_31(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 31
	}

	function consulta_32(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 32
	}

	function consulta_33(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 33
	}

	function consulta_34(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 34
	}

	function consulta_35(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 35
	}

	function consulta_36(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 36
	}

	function consulta_37(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 37
	}

	function consulta_38(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 38
	}

	function consulta_39(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 39
	}

	function consulta_40(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 40
	}

	function consulta_41(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 41
	}

	function consulta_42(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 42
	}

	function consulta_43(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 43
	}

	function consulta_44(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 44
	}

	function consulta_45(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 45
	}

	function consulta_46(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 46
	}

	function consulta_47(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 47
	}

	function consulta_48(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 48
	}

	function consulta_49(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 49
	}

	function consulta_50(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-close())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 50
	}

	function consulta_51(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 51
	}

	function consulta_52(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 52
	}

	function consulta_53(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 53
	}

	function consulta_54(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw()-deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 54
	}

	function consulta_55(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 55
	}

	function consulta_56(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close()-deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 56
	}

	function consulta_57(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 57
	}

	function consulta_58(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 58
	}

	function consulta_59(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (beneficiaryWithdraw())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 59
	}

	function consulta_60(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 60
	}

	function consulta_61(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (close())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 61
	}

	function consulta_62(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> (deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 62
	}

	function consulta_63(address payable payee, address payable payee_destino) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---withdraw--> ()
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		withdraw(payee);
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee_destino))))));  // Consulta 63
	}

	function consulta_64(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee)))));  // Consulta 64
	}

	function consulta_65(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 65
	}

	function consulta_66(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 66
	}

	function consulta_67(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 67
	}

	function consulta_68(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)))));  // Consulta 68
	}

	function consulta_69(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 69
	}

	function consulta_70(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 70
	}

	function consulta_71(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 71
	}

	function consulta_72(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 72
	}

	function consulta_73(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 73
	}

	function consulta_74(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 74
	}

	function consulta_75(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 75
	}

	function consulta_76(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 76
	}

	function consulta_77(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 77
	}

	function consulta_78(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 78
	}

	function consulta_79(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 79
	}

	function consulta_80(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 80
	}

	function consulta_81(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 81
	}

	function consulta_82(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 82
	}

	function consulta_83(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 83
	}

	function consulta_84(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 84
	}

	function consulta_85(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 85
	}

	function consulta_86(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 86
	}

	function consulta_87(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 87
	}

	function consulta_88(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 88
	}

	function consulta_89(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 89
	}

	function consulta_90(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 90
	}

	function consulta_91(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 91
	}

	function consulta_92(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 92
	}

	function consulta_93(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 93
	}

	function consulta_94(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 94
	}

	function consulta_95(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 95
	}

	function consulta_96(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 96
	}

	function consulta_97(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 97
	}

	function consulta_98(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 98
	}

	function consulta_99(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 99
	}

	function consulta_100(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 100
	}

	function consulta_101(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 101
	}

	function consulta_102(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 102
	}

	function consulta_103(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 103
	}

	function consulta_104(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 104
	}

	function consulta_105(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 105
	}

	function consulta_106(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (transferPrimary(recipient)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)))));  // Consulta 106
	}

	function consulta_107(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 107
	}

	function consulta_108(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 108
	}

	function consulta_109(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 109
	}

	function consulta_110(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 110
	}

	function consulta_111(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 111
	}

	function consulta_112(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 112
	}

	function consulta_113(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 113
	}

	function consulta_114(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-close())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 114
	}

	function consulta_115(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 115
	}

	function consulta_116(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && ((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 116
	}

	function consulta_117(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 117
	}

	function consulta_118(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 118
	}

	function consulta_119(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee)-enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 119
	}

	function consulta_120(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close()-deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 120
	}

	function consulta_121(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (transferPrimary(recipient))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!(((true && (_beneficiary != address(this)))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 121
	}

	function consulta_122(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (withdraw(payee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this)))))));  // Consulta 122
	}

	function consulta_123(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (beneficiaryWithdraw())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed)) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 123
	}

	function consulta_124(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (enableRefunds())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 124
	}

	function consulta_125(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (close())
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 125
	}

	function consulta_126(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> (deposit(refundee))
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 126
	}

	function consulta_127(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)-withdraw(payee)) ---transferPrimary--> ()
		require(((true && (_beneficiary != address(this)))) && (((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))) && (!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))));
		transferPrimary(recipient);
		assert(!((!(((_state == State.Closed && address(this).balance > 0) && (_beneficiary != address(this))) && (_state == State.Closed))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!(((_state == State.Active) && (_beneficiary != address(this))) && (_state == State.Active))) && (!((true && (_beneficiary != address(this))))) && (!(((depositsCount > 0 && _state == State.Refunding) && (_beneficiary != address(this))) && (withdrawalAllowed(payee))))));  // Consulta 127
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
