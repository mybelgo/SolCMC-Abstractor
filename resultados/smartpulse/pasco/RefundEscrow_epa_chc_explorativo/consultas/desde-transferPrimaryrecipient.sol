// https://github.com/j-godoy/PASCo/blob/main/Contracts/RefundEscrow.sol

// File: installed_contracts/openzeppelin-solidity/contracts/payment/escrow/RefundEscrow.sol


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
contract RefundEscrow {
    using SafeMath for uint256;

    enum State { Active, Refunding, Closed }

    event RefundsClosed();
    event RefundsEnabled();

    State private _state;
    address payable private _beneficiary;
    address private _primary;

    /**
     * @dev Constructor.
     * @param beneficiary The beneficiary of the deposits.
     */
    function _constructor_(address payable beneficiary) el_constructor public {
		depositsCount = 0;
        require(beneficiary != address(0));
        _beneficiary = beneficiary;
        _state = State.Active;
        _primary = msg.sender;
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
    function primary() fue_construido  public view returns (address) {
        return _primary;
    }

    /**
     * @dev Transfers contract to a new primary.
     * @param recipient The address of new primary.
     */
    function transferPrimary(address recipient) fue_construido  public onlyPrimary {
        require(recipient != address(0));
        _primary = recipient;
        // emit PrimaryTransferred(_primary);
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
    function deposit(address refundee) fue_construido  public payable onlyPrimary {
        require(_state == State.Active);
        depositInternal(refundee);
    }

    /**
     * @dev Allows for the beneficiary to withdraw their funds, rejecting
     * further deposits.
     */
    function close() fue_construido  public onlyPrimary  {
        require(_state == State.Active);
        _state = State.Closed;
        //emit RefundsClosed();
    }

    /**
     * @dev Allows for refunds to take place, rejecting further deposits.
     */
    function enableRefunds() fue_construido  public  onlyPrimary{
        require(_state == State.Active);
        _state = State.Refunding;
        //emit RefundsEnabled();
    }

    /**
     * @dev Withdraws the beneficiary's funds.
     */
    function beneficiaryWithdraw() fue_construido  public {
        require(_state == State.Closed);
        require(address(this).balance > 0);
        _beneficiary.transfer(address(this).balance);
    }

    /**
     * @dev Returns whether refundees can withdraw their deposits (be refunded). The overridden function receives a
     * 'payee' argument, but we ignore it here since the condition is global, not per-payee.
     */
    function withdrawalAllowed(address) fue_construido  internal view returns (bool) {
        return _state == State.Refunding;
    }

    uint depositsCount;

    event Deposited(address indexed payee, uint256 weiAmount);
    event Withdrawn(address indexed payee, uint256 weiAmount);

    mapping(address => uint256) private _deposits;

    function depositsOf(address payee) fue_construido  internal view returns (uint256) {
        return _deposits[payee];
    }

    /**
     * @dev Stores the sent amount as credit to be withdrawn.
     * @param payee The destination address of the funds.
     */
    function depositInternal(address payee) fue_construido  internal {
        uint256 amount = msg.value;
        if (_deposits[payee] == 0) {
            depositsCount += 1;
        }
        _deposits[payee] = _deposits[payee].add(amount);
        //emit Deposited(payee, amount);
    }

    /**
     * @dev Withdraw accumulated balance for a payee.
     * @param payee The address whose funds will be withdrawn and transferred to.
     */
    function withdrawInternal(address payable payee) fue_construido  internal  {
        uint256 payment = _deposits[payee];
        _deposits[payee] = 0;
        payee.transfer(payment);
        depositsCount -= 1;
       // emit Withdrawn(payee, payment);
    }


    function withdraw(address payable payee) fue_construido  public onlyPrimary {
        require(withdrawalAllowed(payee));
        require(depositsCount > 0);
        require(_deposits[payee] > 0);
        withdrawInternal(payee);
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));  // Consulta 0
	}

	function consulta_1(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!true)));  // Consulta 1
	}

	function consulta_2(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 2
	}

	function consulta_3(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 3
	}

	function consulta_4(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 4
	}

	function consulta_5(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)))));  // Consulta 5
	}

	function consulta_6(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 6
	}

	function consulta_7(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 7
	}

	function consulta_8(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 8
	}

	function consulta_9(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 9
	}

	function consulta_10(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!true)));  // Consulta 10
	}

	function consulta_11(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 11
	}

	function consulta_12(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 12
	}

	function consulta_13(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 13
	}

	function consulta_14(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 14
	}

	function consulta_15(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 15
	}

	function consulta_16(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 16
	}

	function consulta_17(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 17
	}

	function consulta_18(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 18
	}

	function consulta_19(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 19
	}

	function consulta_20(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee)-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 20
	}

	function consulta_21(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 21
	}

	function consulta_22(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 22
	}

	function consulta_23(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 23
	}

	function consulta_24(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 24
	}

	function consulta_25(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 25
	}

	function consulta_26(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 26
	}

	function consulta_27(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 27
	}

	function consulta_28(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 28
	}

	function consulta_29(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 29
	}

	function consulta_30(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-deposit(refundee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 30
	}

	function consulta_31(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 31
	}

	function consulta_32(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 32
	}

	function consulta_33(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (enableRefunds()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 33
	}

	function consulta_34(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 34
	}

	function consulta_35(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 35
	}

	function consulta_36(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 36
	}

	function consulta_37(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 37
	}

	function consulta_38(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 38
	}

	function consulta_39(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee)-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 39
	}

	function consulta_40(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 40
	}

	function consulta_41(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee)-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 41
	}

	function consulta_42(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 42
	}

	function consulta_43(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (enableRefunds()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 43
	}

	function consulta_44(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 44
	}

	function consulta_45(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 45
	}

	function consulta_46(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-close())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 46
	}

	function consulta_47(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 47
	}

	function consulta_48(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 48
	}

	function consulta_49(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-deposit(refundee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 49
	}

	function consulta_50(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 50
	}

	function consulta_51(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-deposit(refundee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 51
	}

	function consulta_52(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (transferPrimary(recipient)-withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!(true && (((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active)))));  // Consulta 52
	}

	function consulta_53(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && true && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 53
	}

	function consulta_54(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (enableRefunds()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 54
	}

	function consulta_55(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close()-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 55
	}

	function consulta_56(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee)-transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 56
	}

	function consulta_57(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (withdraw(payee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true)));  // Consulta 57
	}

	function consulta_58(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (beneficiaryWithdraw())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0)) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 58
	}

	function consulta_59(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (enableRefunds())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 59
	}

	function consulta_60(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (close())
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 60
	}

	function consulta_61(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (deposit(refundee))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((((_state == State.Active)) && (_state == State.Active)) && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 61
	}

	function consulta_62(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> (transferPrimary(recipient))
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 62
	}

	function consulta_63(address recipient, address payable payee) consulta public {
		// (transferPrimary(recipient)) ---transferPrimary--> ()
		require(true && (!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0))));
		transferPrimary(recipient);
		assert(!((!(((_state == State.Closed && address(this).balance > 0)) && (_state == State.Closed) && (address(this).balance > 0))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!(((_state == State.Active)) && (_state == State.Active))) && (!true) && (!(((depositsCount > 0 && _state == State.Refunding)) && (withdrawalAllowed(payee)) && (depositsCount > 0) && (_deposits[payee] > 0)))));  // Consulta 63
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
