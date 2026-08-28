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

	function consulta_0(uint256 _fundingStartBlock, uint256 _fundingEndBlock, address _valueToFindAndRemove, address[] memory _array, uint256 _amount) consulta public payable {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-remove(_valueToFindAndRemove, _array)-t()) ---SetupCrowdsale--> (buy()-checkGoalReached()-remove(_valueToFindAndRemove, _array)-t())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0))) && (((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0)))));  // Consulta 0
	}

	function consulta_1(uint256 _fundingStartBlock, uint256 _fundingEndBlock, address _valueToFindAndRemove, address[] memory _array, uint256 _amount) consulta public payable {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-remove(_valueToFindAndRemove, _array)-t()) ---SetupCrowdsale--> (checkGoalReached()-remove(_valueToFindAndRemove, _array)-t())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!((((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0)))));  // Consulta 1
	}

	function consulta_2(uint256 _fundingStartBlock, uint256 _fundingEndBlock, address _valueToFindAndRemove, address[] memory _array, uint256 _amount) consulta public payable {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-remove(_valueToFindAndRemove, _array)-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-remove(_valueToFindAndRemove, _array)-t())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0)))));  // Consulta 2
	}

	function consulta_3(address _valueToFindAndRemove, address[] memory _array, uint256 _fundingStartBlock, uint256 _fundingEndBlock, uint256 _amount) consulta public payable {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-remove(_valueToFindAndRemove, _array)-t()) ---remove--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-remove(_valueToFindAndRemove, _array)-t())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0))));
		remove(_valueToFindAndRemove, _array);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (true || true) && (((true) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup)))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (!(msg.value == 0)     /* && (msg.data.length == 0) */     && (blockNumber <= fundingEndBlock)     && (blockNumber >= fundingStartBlock)     && (tokensRemaining > 0)))) && (!(((isCrowdSaleSetup) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueArray.length != 0))) && (admin != address(0x0) && owner != address(0x0) && admin == owner && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup))) && ((amountRaisedInWei < fundingMinCapInWei)     && (isCrowdSaleClosed)     && (blockNumber > fundingEndBlock)     && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueArray.length != 0)))));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
