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
	modifier el_constructor { require(!construido); construido = true; delete beneficiary; delete superOwner; delete state; delete owner; _; }

	function consulta_0(address investor, address newOwner, uint256 _amount, address investor_destino, address _direccionTestigo) consulta public payable {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---deposit--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		deposit(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 0
	}

	function consulta_1(address investor, address newOwner, uint256 _amount, address investor_destino, address _direccionTestigo) consulta public payable {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---deposit--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		deposit(investor);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 1
	}

	function consulta_2(uint256 _amount, address investor, address newOwner, uint256 _amount_destino, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---withdraw--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		withdraw(_amount);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount_destino <= address(this).balance &&  _amount_destino > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 2
	}

	function consulta_3(uint256 _amount, address investor, address newOwner, uint256 _amount_destino, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---withdraw--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		withdraw(_amount);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount_destino <= address(this).balance &&  _amount_destino > 0)))));  // Consulta 3
	}

	function consulta_4(address investor, address newOwner, uint256 _amount, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---withdrawAll--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		withdrawAll();
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 4
	}

	function consulta_5(address investor, address newOwner, uint256 _amount, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---withdrawAll--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		withdrawAll();
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 5
	}

	function consulta_6(address investor, address newOwner, uint256 _amount, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---close--> (transferOwnership(newOwner))
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		close();
		assert(!((((true))) && (!(((state == State.GoalReached)) && (state == State.GoalReached))) && (!((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0))) && (!(((state == State.GoalReached)) && (state == State.GoalReached)))));  // Consulta 6
	}

	function consulta_7(address newOwner, address investor, uint256 _amount, address newOwner_destino, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active)))));  // Consulta 7
	}

	function consulta_8(address newOwner, address investor, uint256 _amount, address newOwner_destino, address _direccionTestigo) consulta public {
		// (close()-deposit(investor)-transferOwnership(newOwner)-withdraw(_amount)-withdrawAll()) ---transferOwnership--> (close()-deposit(investor)-transferOwnership(newOwner)-withdrawAll())
		require((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (msg.sender == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))));
		transferOwnership(newOwner);
		assert(!((((state == State.GoalReached)) && (state == State.GoalReached)) && ((((state == State.Active || state == State.GoalReached))) && (state == State.Active || state == State.GoalReached)) && (((true))) && (((state == State.GoalReached)) && (state == State.GoalReached)) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.Refunding)) && (state == State.Refunding))) && (!(((state == State.Active)) && (state == State.Active))) && (!(((state == State.GoalReached)) && (_direccionTestigo == superOwner) && (state == State.GoalReached) && (_amount <= address(this).balance &&  _amount > 0)))));  // Consulta 8
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
