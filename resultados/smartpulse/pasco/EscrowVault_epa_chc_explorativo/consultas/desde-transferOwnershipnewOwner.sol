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

	function consulta_0(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached))));  // Consulta 0
	}

	function consulta_1(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)))));  // Consulta 1
	}

	function consulta_2(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 2
	}

	function consulta_3(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 3
	}

	function consulta_4(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 4
	}

	function consulta_5(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 5
	}

	function consulta_6(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 6
	}

	function consulta_7(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 7
	}

	function consulta_8(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!true)));  // Consulta 8
	}

	function consulta_9(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 9
	}

	function consulta_10(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 10
	}

	function consulta_11(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 11
	}

	function consulta_12(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)))));  // Consulta 12
	}

	function consulta_13(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 13
	}

	function consulta_14(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 14
	}

	function consulta_15(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true)));  // Consulta 15
	}

	function consulta_16(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 16
	}

	function consulta_17(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 17
	}

	function consulta_18(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 18
	}

	function consulta_19(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 19
	}

	function consulta_20(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 20
	}

	function consulta_21(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 21
	}

	function consulta_22(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 22
	}

	function consulta_23(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 23
	}

	function consulta_24(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 24
	}

	function consulta_25(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 25
	}

	function consulta_26(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 26
	}

	function consulta_27(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 27
	}

	function consulta_28(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 28
	}

	function consulta_29(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 29
	}

	function consulta_30(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 30
	}

	function consulta_31(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 31
	}

	function consulta_32(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 32
	}

	function consulta_33(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true)));  // Consulta 33
	}

	function consulta_34(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 34
	}

	function consulta_35(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 35
	}

	function consulta_36(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 36
	}

	function consulta_37(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 37
	}

	function consulta_38(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 38
	}

	function consulta_39(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 39
	}

	function consulta_40(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 40
	}

	function consulta_41(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 41
	}

	function consulta_42(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 42
	}

	function consulta_43(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 43
	}

	function consulta_44(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 44
	}

	function consulta_45(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 45
	}

	function consulta_46(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 46
	}

	function consulta_47(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 47
	}

	function consulta_48(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 48
	}

	function consulta_49(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 49
	}

	function consulta_50(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 50
	}

	function consulta_51(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 51
	}

	function consulta_52(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 52
	}

	function consulta_53(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 53
	}

	function consulta_54(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true)));  // Consulta 54
	}

	function consulta_55(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 55
	}

	function consulta_56(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 56
	}

	function consulta_57(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 57
	}

	function consulta_58(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 58
	}

	function consulta_59(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 59
	}

	function consulta_60(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 60
	}

	function consulta_61(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 61
	}

	function consulta_62(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 62
	}

	function consulta_63(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 63
	}

	function consulta_64(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 64
	}

	function consulta_65(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 65
	}

	function consulta_66(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 66
	}

	function consulta_67(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 67
	}

	function consulta_68(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 68
	}

	function consulta_69(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 69
	}

	function consulta_70(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 70
	}

	function consulta_71(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 71
	}

	function consulta_72(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 72
	}

	function consulta_73(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 73
	}

	function consulta_74(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 74
	}

	function consulta_75(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 75
	}

	function consulta_76(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 76
	}

	function consulta_77(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 77
	}

	function consulta_78(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 78
	}

	function consulta_79(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 79
	}

	function consulta_80(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 80
	}

	function consulta_81(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 81
	}

	function consulta_82(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 82
	}

	function consulta_83(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 83
	}

	function consulta_84(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 84
	}

	function consulta_85(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 85
	}

	function consulta_86(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 86
	}

	function consulta_87(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 87
	}

	function consulta_88(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 88
	}

	function consulta_89(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 89
	}

	function consulta_90(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 90
	}

	function consulta_91(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 91
	}

	function consulta_92(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 92
	}

	function consulta_93(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 93
	}

	function consulta_94(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 94
	}

	function consulta_95(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 95
	}

	function consulta_96(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 96
	}

	function consulta_97(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 97
	}

	function consulta_98(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 98
	}

	function consulta_99(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 99
	}

	function consulta_100(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 100
	}

	function consulta_101(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 101
	}

	function consulta_102(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 102
	}

	function consulta_103(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 103
	}

	function consulta_104(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 104
	}

	function consulta_105(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 105
	}

	function consulta_106(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 106
	}

	function consulta_107(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 107
	}

	function consulta_108(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 108
	}

	function consulta_109(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 109
	}

	function consulta_110(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 110
	}

	function consulta_111(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 111
	}

	function consulta_112(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 112
	}

	function consulta_113(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 113
	}

	function consulta_114(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 114
	}

	function consulta_115(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 115
	}

	function consulta_116(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 116
	}

	function consulta_117(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 117
	}

	function consulta_118(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 118
	}

	function consulta_119(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 119
	}

	function consulta_120(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 120
	}

	function consulta_121(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 121
	}

	function consulta_122(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 122
	}

	function consulta_123(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 123
	}

	function consulta_124(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 124
	}

	function consulta_125(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 125
	}

	function consulta_126(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 126
	}

	function consulta_127(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 127
	}

	function consulta_128(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 128
	}

	function consulta_129(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 129
	}

	function consulta_130(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 130
	}

	function consulta_131(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 131
	}

	function consulta_132(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 132
	}

	function consulta_133(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 133
	}

	function consulta_134(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 134
	}

	function consulta_135(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 135
	}

	function consulta_136(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 136
	}

	function consulta_137(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 137
	}

	function consulta_138(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 138
	}

	function consulta_139(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 139
	}

	function consulta_140(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 140
	}

	function consulta_141(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 141
	}

	function consulta_142(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 142
	}

	function consulta_143(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 143
	}

	function consulta_144(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 144
	}

	function consulta_145(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 145
	}

	function consulta_146(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 146
	}

	function consulta_147(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 147
	}

	function consulta_148(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 148
	}

	function consulta_149(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 149
	}

	function consulta_150(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 150
	}

	function consulta_151(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 151
	}

	function consulta_152(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 152
	}

	function consulta_153(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 153
	}

	function consulta_154(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 154
	}

	function consulta_155(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 155
	}

	function consulta_156(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 156
	}

	function consulta_157(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 157
	}

	function consulta_158(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 158
	}

	function consulta_159(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 159
	}

	function consulta_160(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 160
	}

	function consulta_161(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 161
	}

	function consulta_162(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 162
	}

	function consulta_163(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 163
	}

	function consulta_164(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 164
	}

	function consulta_165(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 165
	}

	function consulta_166(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 166
	}

	function consulta_167(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 167
	}

	function consulta_168(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 168
	}

	function consulta_169(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 169
	}

	function consulta_170(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 170
	}

	function consulta_171(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 171
	}

	function consulta_172(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 172
	}

	function consulta_173(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 173
	}

	function consulta_174(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 174
	}

	function consulta_175(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 175
	}

	function consulta_176(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 176
	}

	function consulta_177(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 177
	}

	function consulta_178(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 178
	}

	function consulta_179(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 179
	}

	function consulta_180(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 180
	}

	function consulta_181(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 181
	}

	function consulta_182(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 182
	}

	function consulta_183(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 183
	}

	function consulta_184(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 184
	}

	function consulta_185(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 185
	}

	function consulta_186(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 186
	}

	function consulta_187(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 187
	}

	function consulta_188(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 188
	}

	function consulta_189(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 189
	}

	function consulta_190(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 190
	}

	function consulta_191(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 191
	}

	function consulta_192(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 192
	}

	function consulta_193(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 193
	}

	function consulta_194(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 194
	}

	function consulta_195(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 195
	}

	function consulta_196(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 196
	}

	function consulta_197(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 197
	}

	function consulta_198(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 198
	}

	function consulta_199(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 199
	}

	function consulta_200(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 200
	}

	function consulta_201(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 201
	}

	function consulta_202(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 202
	}

	function consulta_203(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 203
	}

	function consulta_204(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 204
	}

	function consulta_205(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 205
	}

	function consulta_206(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 206
	}

	function consulta_207(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 207
	}

	function consulta_208(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 208
	}

	function consulta_209(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 209
	}

	function consulta_210(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 210
	}

	function consulta_211(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 211
	}

	function consulta_212(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 212
	}

	function consulta_213(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 213
	}

	function consulta_214(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 214
	}

	function consulta_215(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 215
	}

	function consulta_216(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 216
	}

	function consulta_217(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 217
	}

	function consulta_218(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 218
	}

	function consulta_219(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 219
	}

	function consulta_220(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 220
	}

	function consulta_221(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 221
	}

	function consulta_222(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 222
	}

	function consulta_223(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 223
	}

	function consulta_224(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 224
	}

	function consulta_225(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 225
	}

	function consulta_226(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 226
	}

	function consulta_227(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 227
	}

	function consulta_228(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 228
	}

	function consulta_229(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 229
	}

	function consulta_230(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 230
	}

	function consulta_231(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 231
	}

	function consulta_232(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 232
	}

	function consulta_233(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (withdraw(_amount)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 233
	}

	function consulta_234(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 234
	}

	function consulta_235(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 235
	}

	function consulta_236(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 236
	}

	function consulta_237(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 237
	}

	function consulta_238(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 238
	}

	function consulta_239(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 239
	}

	function consulta_240(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 240
	}

	function consulta_241(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 241
	}

	function consulta_242(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 242
	}

	function consulta_243(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 243
	}

	function consulta_244(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 244
	}

	function consulta_245(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 245
	}

	function consulta_246(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 246
	}

	function consulta_247(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 247
	}

	function consulta_248(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (refund(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 248
	}

	function consulta_249(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 249
	}

	function consulta_250(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (close())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 250
	}

	function consulta_251(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (withdrawAll())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 251
	}

	function consulta_252(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (withdraw(_amount))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 252
	}

	function consulta_253(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached())
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 253
	}

	function consulta_254(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor))
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 254
	}

	function consulta_255(address newOwner, uint256 _amount) consulta public {
		// (transferOwnership(newOwner)) ---transferOwnership--> ()
		require(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 255
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
