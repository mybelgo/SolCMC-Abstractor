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

	function consulta_0(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached))));  // Consulta 0
	}

	function consulta_1(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)))));  // Consulta 1
	}

	function consulta_2(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 2
	}

	function consulta_3(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 3
	}

	function consulta_4(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 4
	}

	function consulta_5(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 5
	}

	function consulta_6(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 6
	}

	function consulta_7(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 7
	}

	function consulta_8(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!true)));  // Consulta 8
	}

	function consulta_9(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 9
	}

	function consulta_10(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 10
	}

	function consulta_11(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 11
	}

	function consulta_12(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)))));  // Consulta 12
	}

	function consulta_13(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 13
	}

	function consulta_14(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 14
	}

	function consulta_15(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true)));  // Consulta 15
	}

	function consulta_16(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 16
	}

	function consulta_17(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 17
	}

	function consulta_18(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 18
	}

	function consulta_19(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 19
	}

	function consulta_20(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 20
	}

	function consulta_21(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 21
	}

	function consulta_22(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 22
	}

	function consulta_23(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 23
	}

	function consulta_24(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 24
	}

	function consulta_25(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 25
	}

	function consulta_26(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 26
	}

	function consulta_27(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 27
	}

	function consulta_28(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 28
	}

	function consulta_29(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 29
	}

	function consulta_30(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 30
	}

	function consulta_31(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 31
	}

	function consulta_32(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 32
	}

	function consulta_33(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true)));  // Consulta 33
	}

	function consulta_34(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 34
	}

	function consulta_35(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 35
	}

	function consulta_36(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 36
	}

	function consulta_37(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 37
	}

	function consulta_38(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 38
	}

	function consulta_39(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 39
	}

	function consulta_40(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 40
	}

	function consulta_41(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 41
	}

	function consulta_42(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 42
	}

	function consulta_43(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 43
	}

	function consulta_44(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 44
	}

	function consulta_45(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 45
	}

	function consulta_46(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 46
	}

	function consulta_47(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 47
	}

	function consulta_48(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 48
	}

	function consulta_49(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 49
	}

	function consulta_50(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 50
	}

	function consulta_51(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 51
	}

	function consulta_52(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 52
	}

	function consulta_53(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 53
	}

	function consulta_54(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true)));  // Consulta 54
	}

	function consulta_55(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 55
	}

	function consulta_56(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 56
	}

	function consulta_57(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 57
	}

	function consulta_58(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 58
	}

	function consulta_59(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 59
	}

	function consulta_60(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 60
	}

	function consulta_61(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 61
	}

	function consulta_62(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 62
	}

	function consulta_63(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 63
	}

	function consulta_64(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 64
	}

	function consulta_65(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 65
	}

	function consulta_66(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 66
	}

	function consulta_67(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 67
	}

	function consulta_68(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 68
	}

	function consulta_69(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 69
	}

	function consulta_70(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 70
	}

	function consulta_71(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 71
	}

	function consulta_72(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 72
	}

	function consulta_73(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 73
	}

	function consulta_74(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 74
	}

	function consulta_75(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 75
	}

	function consulta_76(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 76
	}

	function consulta_77(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 77
	}

	function consulta_78(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 78
	}

	function consulta_79(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 79
	}

	function consulta_80(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 80
	}

	function consulta_81(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 81
	}

	function consulta_82(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 82
	}

	function consulta_83(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 83
	}

	function consulta_84(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 84
	}

	function consulta_85(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 85
	}

	function consulta_86(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 86
	}

	function consulta_87(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 87
	}

	function consulta_88(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 88
	}

	function consulta_89(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 89
	}

	function consulta_90(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 90
	}

	function consulta_91(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 91
	}

	function consulta_92(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 92
	}

	function consulta_93(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 93
	}

	function consulta_94(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 94
	}

	function consulta_95(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 95
	}

	function consulta_96(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 96
	}

	function consulta_97(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 97
	}

	function consulta_98(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 98
	}

	function consulta_99(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 99
	}

	function consulta_100(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 100
	}

	function consulta_101(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 101
	}

	function consulta_102(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 102
	}

	function consulta_103(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 103
	}

	function consulta_104(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 104
	}

	function consulta_105(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 105
	}

	function consulta_106(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 106
	}

	function consulta_107(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 107
	}

	function consulta_108(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 108
	}

	function consulta_109(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 109
	}

	function consulta_110(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 110
	}

	function consulta_111(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 111
	}

	function consulta_112(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 112
	}

	function consulta_113(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 113
	}

	function consulta_114(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 114
	}

	function consulta_115(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 115
	}

	function consulta_116(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 116
	}

	function consulta_117(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 117
	}

	function consulta_118(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 118
	}

	function consulta_119(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 119
	}

	function consulta_120(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 120
	}

	function consulta_121(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 121
	}

	function consulta_122(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 122
	}

	function consulta_123(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 123
	}

	function consulta_124(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 124
	}

	function consulta_125(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 125
	}

	function consulta_126(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 126
	}

	function consulta_127(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 127
	}

	function consulta_128(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 128
	}

	function consulta_129(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 129
	}

	function consulta_130(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 130
	}

	function consulta_131(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 131
	}

	function consulta_132(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 132
	}

	function consulta_133(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 133
	}

	function consulta_134(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 134
	}

	function consulta_135(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 135
	}

	function consulta_136(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 136
	}

	function consulta_137(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 137
	}

	function consulta_138(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 138
	}

	function consulta_139(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 139
	}

	function consulta_140(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 140
	}

	function consulta_141(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 141
	}

	function consulta_142(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 142
	}

	function consulta_143(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 143
	}

	function consulta_144(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 144
	}

	function consulta_145(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 145
	}

	function consulta_146(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 146
	}

	function consulta_147(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 147
	}

	function consulta_148(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 148
	}

	function consulta_149(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 149
	}

	function consulta_150(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 150
	}

	function consulta_151(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 151
	}

	function consulta_152(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 152
	}

	function consulta_153(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 153
	}

	function consulta_154(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 154
	}

	function consulta_155(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 155
	}

	function consulta_156(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 156
	}

	function consulta_157(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 157
	}

	function consulta_158(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 158
	}

	function consulta_159(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 159
	}

	function consulta_160(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 160
	}

	function consulta_161(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 161
	}

	function consulta_162(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 162
	}

	function consulta_163(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 163
	}

	function consulta_164(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 164
	}

	function consulta_165(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 165
	}

	function consulta_166(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 166
	}

	function consulta_167(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 167
	}

	function consulta_168(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 168
	}

	function consulta_169(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 169
	}

	function consulta_170(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 170
	}

	function consulta_171(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 171
	}

	function consulta_172(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 172
	}

	function consulta_173(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 173
	}

	function consulta_174(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 174
	}

	function consulta_175(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 175
	}

	function consulta_176(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 176
	}

	function consulta_177(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 177
	}

	function consulta_178(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 178
	}

	function consulta_179(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 179
	}

	function consulta_180(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 180
	}

	function consulta_181(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 181
	}

	function consulta_182(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 182
	}

	function consulta_183(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 183
	}

	function consulta_184(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 184
	}

	function consulta_185(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 185
	}

	function consulta_186(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 186
	}

	function consulta_187(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 187
	}

	function consulta_188(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 188
	}

	function consulta_189(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 189
	}

	function consulta_190(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 190
	}

	function consulta_191(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 191
	}

	function consulta_192(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 192
	}

	function consulta_193(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 193
	}

	function consulta_194(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 194
	}

	function consulta_195(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 195
	}

	function consulta_196(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 196
	}

	function consulta_197(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 197
	}

	function consulta_198(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 198
	}

	function consulta_199(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 199
	}

	function consulta_200(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 200
	}

	function consulta_201(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 201
	}

	function consulta_202(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 202
	}

	function consulta_203(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 203
	}

	function consulta_204(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 204
	}

	function consulta_205(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 205
	}

	function consulta_206(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 206
	}

	function consulta_207(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 207
	}

	function consulta_208(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 208
	}

	function consulta_209(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 209
	}

	function consulta_210(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 210
	}

	function consulta_211(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 211
	}

	function consulta_212(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 212
	}

	function consulta_213(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 213
	}

	function consulta_214(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 214
	}

	function consulta_215(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 215
	}

	function consulta_216(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 216
	}

	function consulta_217(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 217
	}

	function consulta_218(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 218
	}

	function consulta_219(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 219
	}

	function consulta_220(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 220
	}

	function consulta_221(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 221
	}

	function consulta_222(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 222
	}

	function consulta_223(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 223
	}

	function consulta_224(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 224
	}

	function consulta_225(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 225
	}

	function consulta_226(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 226
	}

	function consulta_227(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 227
	}

	function consulta_228(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 228
	}

	function consulta_229(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 229
	}

	function consulta_230(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 230
	}

	function consulta_231(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 231
	}

	function consulta_232(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 232
	}

	function consulta_233(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 233
	}

	function consulta_234(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 234
	}

	function consulta_235(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 235
	}

	function consulta_236(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 236
	}

	function consulta_237(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 237
	}

	function consulta_238(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 238
	}

	function consulta_239(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 239
	}

	function consulta_240(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 240
	}

	function consulta_241(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 241
	}

	function consulta_242(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 242
	}

	function consulta_243(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close()-deposit(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 243
	}

	function consulta_244(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 244
	}

	function consulta_245(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 245
	}

	function consulta_246(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 246
	}

	function consulta_247(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 247
	}

	function consulta_248(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 248
	}

	function consulta_249(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 249
	}

	function consulta_250(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (close())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 250
	}

	function consulta_251(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 251
	}

	function consulta_252(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 252
	}

	function consulta_253(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 253
	}

	function consulta_254(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> (deposit(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 254
	}

	function consulta_255(address payable investor, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---refund--> ()
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		refund(investor);
		assert(!((!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 255
	}

	function consulta_256(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached))));  // Consulta 256
	}

	function consulta_257(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)))));  // Consulta 257
	}

	function consulta_258(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 258
	}

	function consulta_259(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 259
	}

	function consulta_260(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 260
	}

	function consulta_261(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 261
	}

	function consulta_262(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 262
	}

	function consulta_263(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 263
	}

	function consulta_264(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!true)));  // Consulta 264
	}

	function consulta_265(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 265
	}

	function consulta_266(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 266
	}

	function consulta_267(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 267
	}

	function consulta_268(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)))));  // Consulta 268
	}

	function consulta_269(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 269
	}

	function consulta_270(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 270
	}

	function consulta_271(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true)));  // Consulta 271
	}

	function consulta_272(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 272
	}

	function consulta_273(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 273
	}

	function consulta_274(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 274
	}

	function consulta_275(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 275
	}

	function consulta_276(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 276
	}

	function consulta_277(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 277
	}

	function consulta_278(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 278
	}

	function consulta_279(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 279
	}

	function consulta_280(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 280
	}

	function consulta_281(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 281
	}

	function consulta_282(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 282
	}

	function consulta_283(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 283
	}

	function consulta_284(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 284
	}

	function consulta_285(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 285
	}

	function consulta_286(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 286
	}

	function consulta_287(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 287
	}

	function consulta_288(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 288
	}

	function consulta_289(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true)));  // Consulta 289
	}

	function consulta_290(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 290
	}

	function consulta_291(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 291
	}

	function consulta_292(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 292
	}

	function consulta_293(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 293
	}

	function consulta_294(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 294
	}

	function consulta_295(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 295
	}

	function consulta_296(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 296
	}

	function consulta_297(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 297
	}

	function consulta_298(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 298
	}

	function consulta_299(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 299
	}

	function consulta_300(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 300
	}

	function consulta_301(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 301
	}

	function consulta_302(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 302
	}

	function consulta_303(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 303
	}

	function consulta_304(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 304
	}

	function consulta_305(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 305
	}

	function consulta_306(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 306
	}

	function consulta_307(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 307
	}

	function consulta_308(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 308
	}

	function consulta_309(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 309
	}

	function consulta_310(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true)));  // Consulta 310
	}

	function consulta_311(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 311
	}

	function consulta_312(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 312
	}

	function consulta_313(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 313
	}

	function consulta_314(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 314
	}

	function consulta_315(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 315
	}

	function consulta_316(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 316
	}

	function consulta_317(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 317
	}

	function consulta_318(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 318
	}

	function consulta_319(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 319
	}

	function consulta_320(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 320
	}

	function consulta_321(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 321
	}

	function consulta_322(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 322
	}

	function consulta_323(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 323
	}

	function consulta_324(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 324
	}

	function consulta_325(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 325
	}

	function consulta_326(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 326
	}

	function consulta_327(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 327
	}

	function consulta_328(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 328
	}

	function consulta_329(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 329
	}

	function consulta_330(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 330
	}

	function consulta_331(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 331
	}

	function consulta_332(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 332
	}

	function consulta_333(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 333
	}

	function consulta_334(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 334
	}

	function consulta_335(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 335
	}

	function consulta_336(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 336
	}

	function consulta_337(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 337
	}

	function consulta_338(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 338
	}

	function consulta_339(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 339
	}

	function consulta_340(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 340
	}

	function consulta_341(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 341
	}

	function consulta_342(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 342
	}

	function consulta_343(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 343
	}

	function consulta_344(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 344
	}

	function consulta_345(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 345
	}

	function consulta_346(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 346
	}

	function consulta_347(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 347
	}

	function consulta_348(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 348
	}

	function consulta_349(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 349
	}

	function consulta_350(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 350
	}

	function consulta_351(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 351
	}

	function consulta_352(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 352
	}

	function consulta_353(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 353
	}

	function consulta_354(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 354
	}

	function consulta_355(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 355
	}

	function consulta_356(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 356
	}

	function consulta_357(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 357
	}

	function consulta_358(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 358
	}

	function consulta_359(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 359
	}

	function consulta_360(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 360
	}

	function consulta_361(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 361
	}

	function consulta_362(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 362
	}

	function consulta_363(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 363
	}

	function consulta_364(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 364
	}

	function consulta_365(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 365
	}

	function consulta_366(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 366
	}

	function consulta_367(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 367
	}

	function consulta_368(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 368
	}

	function consulta_369(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 369
	}

	function consulta_370(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 370
	}

	function consulta_371(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 371
	}

	function consulta_372(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 372
	}

	function consulta_373(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 373
	}

	function consulta_374(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 374
	}

	function consulta_375(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 375
	}

	function consulta_376(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 376
	}

	function consulta_377(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 377
	}

	function consulta_378(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 378
	}

	function consulta_379(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 379
	}

	function consulta_380(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding)))));  // Consulta 380
	}

	function consulta_381(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 381
	}

	function consulta_382(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 382
	}

	function consulta_383(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 383
	}

	function consulta_384(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 384
	}

	function consulta_385(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 385
	}

	function consulta_386(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 386
	}

	function consulta_387(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 387
	}

	function consulta_388(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 388
	}

	function consulta_389(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 389
	}

	function consulta_390(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 390
	}

	function consulta_391(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 391
	}

	function consulta_392(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 392
	}

	function consulta_393(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 393
	}

	function consulta_394(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 394
	}

	function consulta_395(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 395
	}

	function consulta_396(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 396
	}

	function consulta_397(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 397
	}

	function consulta_398(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 398
	}

	function consulta_399(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 399
	}

	function consulta_400(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 400
	}

	function consulta_401(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 401
	}

	function consulta_402(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 402
	}

	function consulta_403(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 403
	}

	function consulta_404(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 404
	}

	function consulta_405(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 405
	}

	function consulta_406(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 406
	}

	function consulta_407(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 407
	}

	function consulta_408(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 408
	}

	function consulta_409(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 409
	}

	function consulta_410(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 410
	}

	function consulta_411(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 411
	}

	function consulta_412(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 412
	}

	function consulta_413(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 413
	}

	function consulta_414(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 414
	}

	function consulta_415(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 415
	}

	function consulta_416(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 416
	}

	function consulta_417(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 417
	}

	function consulta_418(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 418
	}

	function consulta_419(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 419
	}

	function consulta_420(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 420
	}

	function consulta_421(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 421
	}

	function consulta_422(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 422
	}

	function consulta_423(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 423
	}

	function consulta_424(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 424
	}

	function consulta_425(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 425
	}

	function consulta_426(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 426
	}

	function consulta_427(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 427
	}

	function consulta_428(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 428
	}

	function consulta_429(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 429
	}

	function consulta_430(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 430
	}

	function consulta_431(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 431
	}

	function consulta_432(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 432
	}

	function consulta_433(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 433
	}

	function consulta_434(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 434
	}

	function consulta_435(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 435
	}

	function consulta_436(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 436
	}

	function consulta_437(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 437
	}

	function consulta_438(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 438
	}

	function consulta_439(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 439
	}

	function consulta_440(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 440
	}

	function consulta_441(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 441
	}

	function consulta_442(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 442
	}

	function consulta_443(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 443
	}

	function consulta_444(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 444
	}

	function consulta_445(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 445
	}

	function consulta_446(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 446
	}

	function consulta_447(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 447
	}

	function consulta_448(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 448
	}

	function consulta_449(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 449
	}

	function consulta_450(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 450
	}

	function consulta_451(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 451
	}

	function consulta_452(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 452
	}

	function consulta_453(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true)));  // Consulta 453
	}

	function consulta_454(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 454
	}

	function consulta_455(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 455
	}

	function consulta_456(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 456
	}

	function consulta_457(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 457
	}

	function consulta_458(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 458
	}

	function consulta_459(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 459
	}

	function consulta_460(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 460
	}

	function consulta_461(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 461
	}

	function consulta_462(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 462
	}

	function consulta_463(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 463
	}

	function consulta_464(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 464
	}

	function consulta_465(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 465
	}

	function consulta_466(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 466
	}

	function consulta_467(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 467
	}

	function consulta_468(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 468
	}

	function consulta_469(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 469
	}

	function consulta_470(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 470
	}

	function consulta_471(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 471
	}

	function consulta_472(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 472
	}

	function consulta_473(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 473
	}

	function consulta_474(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 474
	}

	function consulta_475(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 475
	}

	function consulta_476(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 476
	}

	function consulta_477(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 477
	}

	function consulta_478(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && true && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 478
	}

	function consulta_479(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 479
	}

	function consulta_480(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 480
	}

	function consulta_481(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 481
	}

	function consulta_482(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 482
	}

	function consulta_483(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 483
	}

	function consulta_484(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 484
	}

	function consulta_485(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 485
	}

	function consulta_486(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 486
	}

	function consulta_487(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 487
	}

	function consulta_488(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 488
	}

	function consulta_489(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (withdraw(_amount)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true)));  // Consulta 489
	}

	function consulta_490(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 490
	}

	function consulta_491(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 491
	}

	function consulta_492(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 492
	}

	function consulta_493(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 493
	}

	function consulta_494(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 494
	}

	function consulta_495(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached()-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 495
	}

	function consulta_496(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 496
	}

	function consulta_497(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 497
	}

	function consulta_498(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 498
	}

	function consulta_499(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close()-deposit(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 499
	}

	function consulta_500(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 500
	}

	function consulta_501(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 501
	}

	function consulta_502(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor)-setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 502
	}

	function consulta_503(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (transferOwnership(newOwner))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 503
	}

	function consulta_504(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (refund(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Refunding)) && (state == State.Refunding)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 504
	}

	function consulta_505(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (enableRefunds())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 505
	}

	function consulta_506(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (close())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 506
	}

	function consulta_507(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (withdrawAll())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 507
	}

	function consulta_508(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (withdraw(_amount))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 508
	}

	function consulta_509(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (setGoalReached())
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((((state == State.Active)) && (state == State.Active)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 509
	}

	function consulta_510(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> (deposit(investor))
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!(((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 510
	}

	function consulta_511(address newOwner, uint256 _amount) consulta public {
		// (refund(investor)-transferOwnership(newOwner)) ---transferOwnership--> ()
		require((((state == State.Refunding)) && (state == State.Refunding)) && true && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))));
		transferOwnership(newOwner);
		assert(!((!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!true) && (!(((state == State.GoalReached)) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 511
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
