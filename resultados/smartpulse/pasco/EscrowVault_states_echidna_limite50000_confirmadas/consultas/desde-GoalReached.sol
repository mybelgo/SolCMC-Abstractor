// https://github.com/j-godoy/PASCo/blob/main/Contracts/EscrowVault.sol

// Part of https://etherscan.io/address/0x30b149e87fc634faaca4e46a807a04357b0816d7#code



/**
 * @title SafeMath
 * @dev Math operations with safety checks that throw on error
 */
library SafeMath {

  /**
  * @dev Multiplies two numbers, throws on overflow.
  */
  function mul(uint256 a, uint256 b) internal pure returns (uint256) {
    if (a == 0) {
      return 0;
    }
    uint256 c = a * b;
    require(c / a == b);
    return c;
  }

  /**
  * @dev Integer division of two numbers, truncating the quotient.
  */
  function div(uint256 a, uint256 b) internal pure returns (uint256) {
    // assert(b > 0); // Solidity automatically throws when dividing by 0
    uint256 c = a / b;
    // assert(a == b * c + a % b); // There is no case in which this doesn't hold
    return c;
  }

  /**
  * @dev Substracts two numbers, throws on overflow (i.e. if subtrahend is greater than minuend).
  */
  function sub(uint256 a, uint256 b) internal pure returns (uint256) {
    require(b <= a);
    return a - b;
  }

  /**
  * @dev Adds two numbers, throws on overflow.
  */
  function add(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a + b;
    require(c >= a);
    return c;
  }
}

/**
 * @title Ownable
 * @dev The Ownable contract has an owner address, and provides basic authorization control
 * functions, this simplifies the implementation of "user permissions".
 */
contract Ownable {
  address public owner;


  event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);


  /**
   * @dev The Ownable constructor sets the original `owner` of the contract to the sender
   * account.
   */
  constructor() public {
    owner = msg.sender;
  }

  /**
   * @dev Throws if called by any account other than the owner.
   */
  modifier onlyOwner() {
    require(msg.sender == owner);
    _;
  }

  /**
   * @dev Allows the current owner to transfer control of the contract to a newOwner.
   * @param newOwner The address to transfer ownership to.
   */
  function transferOwnership(address newOwner) public onlyOwner {
    require(newOwner != address(0));
    emit OwnershipTransferred(owner, newOwner);
    owner = newOwner;
  }

}

/**
 * The EscrowVault contract collects crowdsale ethers and allows to refund
 * if softcap soft cap is not reached.
 */
contract EscrowVault is Ownable {
  using SafeMath for uint256;

  enum State { Active, Refunding, GoalReached, Closed }

  mapping (address => uint256) public deposited;
  address payable public beneficiary;
  address public superOwner;
  State public state;

  event GoalReached();
  event RefundsEnabled();
  event Refunded(address indexed beneficiary, uint256 weiAmount);
  event Withdrawal(uint256 weiAmount);
  event Close();

  function _constructor_(address _superOwner, address payable _beneficiary) el_constructor public {
    require(_beneficiary != address(0x0));
    require(_superOwner != address(0x0));
    beneficiary = _beneficiary;
    superOwner = _superOwner;
    state = State.Active;
  }

  function deposit(address investor) fue_construido  onlyOwner public payable {
    require(state == State.Active || state == State.GoalReached);
    deposited[investor] = deposited[investor].add(msg.value);
  }

  function setGoalReached() fue_construido  onlyOwner public {
    require (state == State.Active);
    state = State.GoalReached;
    emit GoalReached();
  }

  function withdraw(uint256 _amount) fue_construido  public {
    require(msg.sender == superOwner);
    require(state == State.GoalReached);
    require (_amount <= address(this).balance &&  _amount > 0);
    beneficiary.transfer(_amount);
    emit Withdrawal(_amount);
  }

  function withdrawAll() fue_construido  onlyOwner public {
    require(state == State.GoalReached);
    uint256 balance = address(this).balance;
    emit Withdrawal(balance);
    beneficiary.transfer(balance);
  }

  function close() fue_construido  onlyOwner public {
    require (state == State.GoalReached);
    withdrawAll();
    state = State.Closed;
    emit Close();
  }

  function enableRefunds() fue_construido  onlyOwner public {
    require(state == State.Active);
    state = State.Refunding;
    emit RefundsEnabled();
  }

  function refund(address payable investor) fue_construido  public {
    require(state == State.Refunding);
    uint256 depositedValue = deposited[investor];
    deposited[investor] = 0;
    investor.transfer(depositedValue);
    emit Refunded(investor, depositedValue);
  }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address investor) consulta public payable {
		// (GoalReached) ---deposit--> (Active)
		require(state == State.GoalReached);
		deposit(investor);
		assert(!(state == State.Active));  // Consulta 0
	}

	function consulta_1(address investor) consulta public payable {
		// (GoalReached) ---deposit--> (Refunding)
		require(state == State.GoalReached);
		deposit(investor);
		assert(!(state == State.Refunding));  // Consulta 1
	}

	function consulta_2(address investor) consulta public payable {
		// (GoalReached) ---deposit--> (GoalReached)
		require(state == State.GoalReached);
		deposit(investor);
		assert(!(state == State.GoalReached));  // Consulta 2
	}

	function consulta_3(address investor) consulta public payable {
		// (GoalReached) ---deposit--> (Closed)
		require(state == State.GoalReached);
		deposit(investor);
		assert(!(state == State.Closed));  // Consulta 3
	}

	function consulta_4(address investor) consulta public payable {
		// (GoalReached) ---deposit--> (complemento)
		require(state == State.GoalReached);
		deposit(investor);
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (GoalReached) ---setGoalReached--> (Active)
		require(state == State.GoalReached);
		setGoalReached();
		assert(!(state == State.Active));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (GoalReached) ---setGoalReached--> (Refunding)
		require(state == State.GoalReached);
		setGoalReached();
		assert(!(state == State.Refunding));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (GoalReached) ---setGoalReached--> (GoalReached)
		require(state == State.GoalReached);
		setGoalReached();
		assert(!(state == State.GoalReached));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (GoalReached) ---setGoalReached--> (Closed)
		require(state == State.GoalReached);
		setGoalReached();
		assert(!(state == State.Closed));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (GoalReached) ---setGoalReached--> (complemento)
		require(state == State.GoalReached);
		setGoalReached();
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 9
	}

	function consulta_10(uint256 _amount) consulta public {
		// (GoalReached) ---withdraw--> (Active)
		require(state == State.GoalReached);
		withdraw(_amount);
		assert(!(state == State.Active));  // Consulta 10
	}

	function consulta_11(uint256 _amount) consulta public {
		// (GoalReached) ---withdraw--> (Refunding)
		require(state == State.GoalReached);
		withdraw(_amount);
		assert(!(state == State.Refunding));  // Consulta 11
	}

	function consulta_12(uint256 _amount) consulta public {
		// (GoalReached) ---withdraw--> (GoalReached)
		require(state == State.GoalReached);
		withdraw(_amount);
		assert(!(state == State.GoalReached));  // Consulta 12
	}

	function consulta_13(uint256 _amount) consulta public {
		// (GoalReached) ---withdraw--> (Closed)
		require(state == State.GoalReached);
		withdraw(_amount);
		assert(!(state == State.Closed));  // Consulta 13
	}

	function consulta_14(uint256 _amount) consulta public {
		// (GoalReached) ---withdraw--> (complemento)
		require(state == State.GoalReached);
		withdraw(_amount);
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (GoalReached) ---withdrawAll--> (Active)
		require(state == State.GoalReached);
		withdrawAll();
		assert(!(state == State.Active));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (GoalReached) ---withdrawAll--> (Refunding)
		require(state == State.GoalReached);
		withdrawAll();
		assert(!(state == State.Refunding));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (GoalReached) ---withdrawAll--> (GoalReached)
		require(state == State.GoalReached);
		withdrawAll();
		assert(!(state == State.GoalReached));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (GoalReached) ---withdrawAll--> (Closed)
		require(state == State.GoalReached);
		withdrawAll();
		assert(!(state == State.Closed));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (GoalReached) ---withdrawAll--> (complemento)
		require(state == State.GoalReached);
		withdrawAll();
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (GoalReached) ---close--> (Active)
		require(state == State.GoalReached);
		close();
		assert(!(state == State.Active));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (GoalReached) ---close--> (Refunding)
		require(state == State.GoalReached);
		close();
		assert(!(state == State.Refunding));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (GoalReached) ---close--> (GoalReached)
		require(state == State.GoalReached);
		close();
		assert(!(state == State.GoalReached));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (GoalReached) ---close--> (Closed)
		require(state == State.GoalReached);
		close();
		assert(!(state == State.Closed));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (GoalReached) ---close--> (complemento)
		require(state == State.GoalReached);
		close();
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (GoalReached) ---enableRefunds--> (Active)
		require(state == State.GoalReached);
		enableRefunds();
		assert(!(state == State.Active));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (GoalReached) ---enableRefunds--> (Refunding)
		require(state == State.GoalReached);
		enableRefunds();
		assert(!(state == State.Refunding));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (GoalReached) ---enableRefunds--> (GoalReached)
		require(state == State.GoalReached);
		enableRefunds();
		assert(!(state == State.GoalReached));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (GoalReached) ---enableRefunds--> (Closed)
		require(state == State.GoalReached);
		enableRefunds();
		assert(!(state == State.Closed));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (GoalReached) ---enableRefunds--> (complemento)
		require(state == State.GoalReached);
		enableRefunds();
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 29
	}

	function consulta_30(address payable investor) consulta public {
		// (GoalReached) ---refund--> (Active)
		require(state == State.GoalReached);
		refund(investor);
		assert(!(state == State.Active));  // Consulta 30
	}

	function consulta_31(address payable investor) consulta public {
		// (GoalReached) ---refund--> (Refunding)
		require(state == State.GoalReached);
		refund(investor);
		assert(!(state == State.Refunding));  // Consulta 31
	}

	function consulta_32(address payable investor) consulta public {
		// (GoalReached) ---refund--> (GoalReached)
		require(state == State.GoalReached);
		refund(investor);
		assert(!(state == State.GoalReached));  // Consulta 32
	}

	function consulta_33(address payable investor) consulta public {
		// (GoalReached) ---refund--> (Closed)
		require(state == State.GoalReached);
		refund(investor);
		assert(!(state == State.Closed));  // Consulta 33
	}

	function consulta_34(address payable investor) consulta public {
		// (GoalReached) ---refund--> (complemento)
		require(state == State.GoalReached);
		refund(investor);
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 34
	}

	function consulta_35(address newOwner) consulta public {
		// (GoalReached) ---transferOwnership--> (Active)
		require(state == State.GoalReached);
		transferOwnership(newOwner);
		assert(!(state == State.Active));  // Consulta 35
	}

	function consulta_36(address newOwner) consulta public {
		// (GoalReached) ---transferOwnership--> (Refunding)
		require(state == State.GoalReached);
		transferOwnership(newOwner);
		assert(!(state == State.Refunding));  // Consulta 36
	}

	function consulta_37(address newOwner) consulta public {
		// (GoalReached) ---transferOwnership--> (GoalReached)
		require(state == State.GoalReached);
		transferOwnership(newOwner);
		assert(!(state == State.GoalReached));  // Consulta 37
	}

	function consulta_38(address newOwner) consulta public {
		// (GoalReached) ---transferOwnership--> (Closed)
		require(state == State.GoalReached);
		transferOwnership(newOwner);
		assert(!(state == State.Closed));  // Consulta 38
	}

	function consulta_39(address newOwner) consulta public {
		// (GoalReached) ---transferOwnership--> (complemento)
		require(state == State.GoalReached);
		transferOwnership(newOwner);
		assert(!(0 + ((state == State.Active)?1:0) + ((state == State.Refunding)?1:0) + ((state == State.GoalReached)?1:0) + ((state == State.Closed)?1:0) == 0));  // Consulta 39
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
