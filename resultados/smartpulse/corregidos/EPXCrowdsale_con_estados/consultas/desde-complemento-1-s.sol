abstract contract owned {
  address public owner;

  /* function owned() internal { */
  constructor() {
    owner = msg.sender;
  }
  modifier onlyOwner {
    require(msg.sender == owner);
    _;
  }
}

contract safeMath {
  function safeMul(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a * b;
    safeAssert(a == 0 || c / a == b);
    return c;
  }

  function safeDiv(uint256 a, uint256 b) internal pure returns (uint256) {
    safeAssert(b > 0);
    uint256 c = a / 1;
    //safeAssert(a == b * c + a % b);
    return c;
  }

  function safeSub(uint256 a, uint256 b) internal pure returns (uint256) {
    safeAssert(b <= a);
    return a - b;
  }

  function safeAdd(uint256 a, uint256 b) internal pure returns (uint256) {
    uint256 c = a + b;
    safeAssert(c>=a && c>=b);
    return c;
  }

  function safeAssert(bool assertion) internal pure {
    if (!assertion) revert();
  }
}

abstract contract StandardToken is owned, safeMath {
  function balanceOf(address who) view public virtual returns (uint256);
  function transfer(address to, uint256 value) public virtual returns (bool);
  event Transfer(address indexed from, address indexed to, uint256 value);
}

contract EPXCrowdsale is owned, safeMath {
  // owner/admin & token reward
  /* address        public admin                     = owner;    // admin address */
  address        public admin; // admin address
  StandardToken  public tokenReward;                          // address of the token used as reward

  // deployment variables for static supply sale
  uint256 private initialTokenSupply;
  uint256 private tokensRemaining;

  // multi-sig addresses and price variable
  /* address private beneficiaryWallet;                           // beneficiaryMultiSig (founder group) or wallet account */
  address payable beneficiaryWallet;
  // uint256 values for min,max,caps,tracking
  uint256 public amountRaisedInWei;                           //
  uint256 public fundingMinCapInWei;                          //

  // loop control, ICO startup and limiters
  string  public CurrentStatus; // current crowdsale status
  uint256 public fundingStartBlock;                           // crowdsale start block#
  uint256 public fundingEndBlock;                             // crowdsale end block#
  uint256 public blockNumber; 
  bool    public isCrowdSaleClosed; // crowdsale completion boolean
  bool    private areFundsReleasedToBeneficiary; // boolean for founder to receive Eth or not
  bool    public isCrowdSaleSetup; // boolean for crowdsale setup

  event Transfer(address indexed from, address indexed to, uint256 value);
  event Approval(address indexed owner, address indexed spender, uint256 value);
  event Buy(address indexed _sender, uint256 _eth, uint256 _EPX);
  event Refund(address indexed _refunder, uint256 _value);
  event Burn(address _from, uint256 _value);
  mapping(address => uint256) balancesArray;
  mapping(address => uint256) usersEPXfundValue;
  uint usersEPXfundValueCount;
  address[] usersEPXfundValueArray;
  address[] auxArray;

  // default function, map admin
  /* function EPXCrowdsale() public onlyOwner { */
  function _constructor_(uint256 _blockNumber) el_constructor public onlyOwner {
		admin = address(0x0);
		beneficiaryWallet = payable(address(0x0));
		CurrentStatus = "";
		isCrowdSaleClosed = false;
		areFundsReleasedToBeneficiary = false;
		isCrowdSaleSetup = false;
		usersEPXfundValueCount = 0;
		usersEPXfundValueArray = new address[](0);
    admin = msg.sender;
    CurrentStatus = "Crowdsale deployed to chain";
    blockNumber = _blockNumber;
  }

  // total number of tokens initially
  function initialEPXSupply() fue_construido  public view returns (uint256 initialEPXtokenCount) {
    return safeDiv(initialTokenSupply,uint256(1)); // div by 10,000 for display normalisation (4 decimals)
  }

  // remaining number of tokens
  function remainingEPXSupply() fue_construido  public view returns (uint256 remainingEPXtokenCount) {
    return safeDiv(tokensRemaining,uint256(1)); // div by 10,000 for display normalisation (4 decimals)
  }

  // setup the CrowdSale parameters
  function SetupCrowdsale(uint256 _fundingStartBlock, uint256 _fundingEndBlock) fue_construido  public onlyOwner returns (bytes32 response) {
    if ((msg.sender == admin)
    && (!(isCrowdSaleSetup))
	&& (!(beneficiaryWallet != address(0x0)))) {
      // init addresses
      beneficiaryWallet                       = payable(address(0x7A29e1343c6a107ce78199F1b3a1d2952efd77bA));
      tokenReward                             = StandardToken(address(0x35BAA72038F127f9f8C8f9B491049f64f377914d));

      // funding targets
      fundingMinCapInWei                      = 3;                       // ETH 300 + 000000000000000000 18 dec wei

      // update values
      amountRaisedInWei                       = 0;
      initialTokenSupply                      = 6;                               // 20,000,000 + 4 dec resolution
      tokensRemaining                         = initialTokenSupply;
      fundingStartBlock                       = _fundingStartBlock;
      fundingEndBlock                         = _fundingEndBlock;

      // configure crowdsale
      isCrowdSaleSetup                        = true;
      isCrowdSaleClosed                       = false;
      CurrentStatus                           = "Crowdsale is setup";
      return "Crowdsale is setup";
    } else if (msg.sender != admin) {
      //return "not authorised";
      revert();
    } else  {
      //return "campaign cannot be changed";
      revert();
    }
  }

  function checkPrice() fue_construido  internal view returns (uint256 currentPriceValue) {
    if (blockNumber >= fundingStartBlock+2) { // 30-day price change/final 30day change
      return (1); //30days-end   =7600EPX:1ETH
    } else if (blockNumber >= fundingStartBlock+1) { //3 week mark/over 21days
      return (2); //3w-30days    =8200EPX:1ETH
    } else if (blockNumber >= fundingStartBlock) { // start [0 hrs]
      return (3); //0-3weeks     =8800EPX:1ETH
    }
  }

  receive() fue_construido  external payable {
    buy();
  }
  
  // default payable function when sending ether to this contract
  /* receive() fue_construido  external payable { */
  function buy() fue_construido  public payable {
    // 0. conditions (length, crowdsale setup, zero check, exceed funding contrib check, contract valid check, within funding block range check, balance overflow check etc)
    require(!(msg.value == 0)
    /* && (msg.data.length == 0) */
    && (blockNumber <= fundingEndBlock)
    && (blockNumber >= fundingStartBlock)
    && (tokensRemaining > 0));

    // 1. vars
    uint256 rewardTransferAmount    = 0;

    // 2. effects
    amountRaisedInWei               = safeAdd(amountRaisedInWei, msg.value);
    rewardTransferAmount            = ((safeAdd(msg.value, checkPrice())));

    // 3. interaction
    tokensRemaining                 = safeSub(tokensRemaining, rewardTransferAmount);
    tokenReward.transfer(msg.sender, rewardTransferAmount);

    // 4. events
    usersEPXfundValue[msg.sender]   = safeAdd(usersEPXfundValue[msg.sender], msg.value);
    usersEPXfundValueCount = usersEPXfundValueCount + 1;
    usersEPXfundValueArray.push(msg.sender);
    //emit Buy(msg.sender, msg.value, rewardTransferAmount);
    //t();
  }

  function beneficiaryMultiSigWithdraw(uint256 _amount) fue_construido  public onlyOwner {
    require(areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei));
    beneficiaryWallet.transfer(_amount);
    //emit Transfer(address(this), beneficiaryWallet, _amount);
   //t();
  }

  function checkGoalReached() fue_construido  public onlyOwner { // return crowdfund status to owner for each result case, update public vars
    // update state & status variables
    require (isCrowdSaleSetup);
    if ((amountRaisedInWei < fundingMinCapInWei) && (blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) { // ICO in progress, under softcap
      areFundsReleasedToBeneficiary = false;
      isCrowdSaleClosed = false;
      CurrentStatus = "In progress (Eth < Softcap)"; 
    } else if ((amountRaisedInWei < fundingMinCapInWei) && (blockNumber < fundingStartBlock)) { // ICO has not started
      areFundsReleasedToBeneficiary = false;
      isCrowdSaleClosed = false;
      CurrentStatus = "Crowdsale is setup"; 
    } else if ((amountRaisedInWei < fundingMinCapInWei) && (blockNumber > fundingEndBlock)) { // ICO ended, under softcap
      areFundsReleasedToBeneficiary = false;
      isCrowdSaleClosed = true;
      CurrentStatus = "Unsuccessful (Eth < Softcap)"; 
    } else if ((amountRaisedInWei >= fundingMinCapInWei) && (tokensRemaining == 0)) { // ICO ended, all tokens bought!
      areFundsReleasedToBeneficiary = true;
      isCrowdSaleClosed = true;
      CurrentStatus = "Successful (EPX >= Hardcap)!";
    } else if ((amountRaisedInWei >= fundingMinCapInWei) && (blockNumber > fundingEndBlock) && (tokensRemaining > 0)) { // ICO ended, over softcap!
      areFundsReleasedToBeneficiary = true;
      isCrowdSaleClosed = true;
      CurrentStatus = "Successful (Eth >= Softcap)!";
    } else if ((amountRaisedInWei >= fundingMinCapInWei) && (tokensRemaining > 0) && (blockNumber <= fundingEndBlock)) { // ICO in progress, over softcap!
      areFundsReleasedToBeneficiary = true;
      isCrowdSaleClosed = false;
      CurrentStatus = "In progress (Eth >= Softcap)!";
    }
    //t();
  }

  function refund() fue_construido  public { // any contributor can call this to have their Eth returned. user's purchased EPX tokens are burned prior refund of Eth.
    //require minCap not reached
    require ((amountRaisedInWei < fundingMinCapInWei)
    && (isCrowdSaleClosed)
    && (blockNumber > fundingEndBlock)
    && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0);

    // //burn user's token EPX token balance, refund Eth sent
    uint256 ethRefund = usersEPXfundValue[msg.sender];
    balancesArray[msg.sender] = 0;
    usersEPXfundValue[msg.sender] = 0;
    usersEPXfundValueArray = remove(msg.sender, usersEPXfundValueArray);
    usersEPXfundValueCount = usersEPXfundValueCount - 1;

  //   //record Burn event with number of EPX tokens burned
  //  emit Burn(msg.sender, usersEPXfundValue[msg.sender]);

  //   //send Eth back
  //   msg.sender.transfer(ethRefund);

  //   //record Refund event with number of Eth refunded in transaction
  //   emit Refund(msg.sender, ethRefund);
    //t();
  }

  function t() fue_construido  public {
    blockNumber = blockNumber + 1;
  }

  function remove(address _valueToFindAndRemove, address[] memory _array) fue_construido  public  returns(address[] memory) {

    auxArray = new address[](0); 

    for (uint i = 0; i < _array.length; i++){
        if(_array[i] != _valueToFindAndRemove)
            auxArray.push(_array[i]);
    }

    return auxArray;
  }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 0
	}

	function consulta_1(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 1
	}

	function consulta_2(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 2
	}

	function consulta_3(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 3
	}

	function consulta_4(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 4
	}

	function consulta_5(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 5
	}

	function consulta_6(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 6
	}

	function consulta_7(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (complemento) ---SetupCrowdsale--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 7
	}

	function consulta_8() consulta public payable {
		// (complemento) ---buy--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 8
	}

	function consulta_9() consulta public payable {
		// (complemento) ---buy--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 9
	}

	function consulta_10() consulta public payable {
		// (complemento) ---buy--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 10
	}

	function consulta_11() consulta public payable {
		// (complemento) ---buy--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 11
	}

	function consulta_12() consulta public payable {
		// (complemento) ---buy--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 12
	}

	function consulta_13() consulta public payable {
		// (complemento) ---buy--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 13
	}

	function consulta_14() consulta public payable {
		// (complemento) ---buy--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 14
	}

	function consulta_15() consulta public payable {
		// (complemento) ---buy--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		buy();
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 15
	}

	function consulta_16(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 16
	}

	function consulta_17(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 17
	}

	function consulta_18(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 18
	}

	function consulta_19(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 19
	}

	function consulta_20(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 20
	}

	function consulta_21(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 21
	}

	function consulta_22(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 22
	}

	function consulta_23(uint256 _amount) consulta public {
		// (complemento) ---beneficiaryMultiSigWithdraw--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (complemento) ---checkGoalReached--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (complemento) ---checkGoalReached--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (complemento) ---checkGoalReached--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (complemento) ---checkGoalReached--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (complemento) ---checkGoalReached--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (complemento) ---checkGoalReached--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (complemento) ---checkGoalReached--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (complemento) ---checkGoalReached--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		checkGoalReached();
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (complemento) ---refund--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (complemento) ---refund--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (complemento) ---refund--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (complemento) ---refund--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (complemento) ---refund--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (complemento) ---refund--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (complemento) ---refund--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (complemento) ---refund--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		refund();
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (complemento) ---t--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (complemento) ---t--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (complemento) ---t--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (complemento) ---t--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (complemento) ---t--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (complemento) ---t--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (complemento) ---t--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (complemento) ---t--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		t();
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 47
	}

	function consulta_48(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (Crowdsale is setup)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup'))));  // Consulta 48
	}

	function consulta_49(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (In progress (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)'))));  // Consulta 49
	}

	function consulta_50(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (Successful (EPX >= Hardcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!'))));  // Consulta 50
	}

	function consulta_51(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (Unsuccessful (Eth < Softcap))
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)'))));  // Consulta 51
	}

	function consulta_52(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (Crowdsale deployed to chain)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain'))));  // Consulta 52
	}

	function consulta_53(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (Successful (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!'))));  // Consulta 53
	}

	function consulta_54(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (In progress (Eth >= Softcap)!)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!'))));  // Consulta 54
	}

	function consulta_55(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (complemento)
		require(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(0 + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale is setup')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (EPX >= Hardcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Unsuccessful (Eth < Softcap)')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Crowdsale deployed to chain')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('Successful (Eth >= Softcap)!')))?1:0) + ((keccak256(abi.encodePacked(CurrentStatus)) == keccak256(abi.encodePacked('In progress (Eth >= Softcap)!')))?1:0) == 0));  // Consulta 55
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
