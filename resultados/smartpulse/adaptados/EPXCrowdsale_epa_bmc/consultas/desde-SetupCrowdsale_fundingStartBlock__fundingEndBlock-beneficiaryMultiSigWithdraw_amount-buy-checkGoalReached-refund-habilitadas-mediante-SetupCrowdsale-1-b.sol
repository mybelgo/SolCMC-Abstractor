/**
 *Submitted for verification at Etherscan.io on 2018-03-03
*/

pragma solidity 0.8.23;
// -------------------------------------------------
// ethPoker.io EPX token - Presale & ICO token sale contract
// contact admin@ethpoker.io for queries
// Revision 20b
// Refunds integrated, full test suite 20r passed
// -------------------------------------------------
// ERC Token Standard #20 interface:
// https://github.com/ethereum/EIPs/issues/20
// EPX contract sources:
// https://github.com/EthPokerIO/ethpokerIO
// ------------------------------------------------
// 2018 improvements:
// - Updates to comply with latest Solidity versioning (0.4.18):
// -   Classification of internal/private vs public functions
// -   Specification of pure functions such as SafeMath integrated functions
// -   Conversion of all constant to view or pure dependant on state changed
// -   Full regression test of code updates
// -   Revision of block number timing for new Ethereum block times
// - Removed duplicate Buy/Transfer event call in buyEPXtokens function (ethScan output verified)
// - Burn event now records number of EPX tokens burned vs Refund event Eth
// - Transfer event now fired when beneficiaryWallet withdraws
// - Gas req optimisation for payable function to maximise compatibility
// - Going live for initial Presale round 02/03/2018
// -------------------------------------------------
// Security reviews passed - cycle 20r
// Functional reviews passed - cycle 20r
// Final code revision and regression test cycle passed - cycle 20r
// -------------------------------------------------

abstract contract owned {
  address public owner;

  /* function owned() internal { */
  constructor() internal {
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
    uint256 c = a / b;
    safeAssert(a == b * c + a % b);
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
  function balanceOf(address who) virtual view public returns (uint256);
  function transfer(address to, uint256 value) virtual public returns (bool);
  event Transfer(address indexed from, address indexed to, uint256 value);
}

contract EPXCrowdsale is owned, safeMath {
  // owner/admin & token reward
  /* address        public admin                     = owner;    // admin address */
  address        public admin;    // admin address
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

  // default function, map admin
  /* function EPXCrowdsale() public onlyOwner { */
  function _constructor_() el_constructor public onlyOwner {
		CurrentStatus = "";
		isCrowdSaleClosed = false;
		areFundsReleasedToBeneficiary = false;
		isCrowdSaleSetup = false;
    admin = msg.sender;
    CurrentStatus = "Crowdsale deployed to chain";
  }

  // total number of tokens initially
  function initialEPXSupply() fue_construido  public view returns (uint256 initialEPXtokenCount) {
    return safeDiv(initialTokenSupply,uint256(10000)); // div by 10,000 for display normalisation (4 decimals)
  }

  // remaining number of tokens
  function remainingEPXSupply() fue_construido  public view returns (uint256 remainingEPXtokenCount) {
    return safeDiv(tokensRemaining,uint256(10000)); // div by 10,000 for display normalisation (4 decimals)
  }

  // setup the CrowdSale parameters
  function SetupCrowdsale(uint256 _fundingStartBlock, uint256 _fundingEndBlock) fue_construido  public onlyOwner returns (bytes32 response) {
    if ((msg.sender == admin)
    && (!(isCrowdSaleSetup))
	&& (!(beneficiaryWallet > address(0)))) {
      // init addresses
      beneficiaryWallet                       = payable(0x7A29e1343c6a107ce78199F1b3a1d2952efd77bA);
      tokenReward                             = StandardToken(0x35BAA72038F127f9f8C8f9B491049f64f377914d);

      // funding targets
      fundingMinCapInWei                      = 30000000000000000000;                       // ETH 300 + 000000000000000000 18 dec wei

      // update values
      amountRaisedInWei                       = 0;
      initialTokenSupply                      = 200000000000;                               // 20,000,000 + 4 dec resolution
      tokensRemaining                         = initialTokenSupply;
      fundingStartBlock                       = _fundingStartBlock;
      fundingEndBlock                         = _fundingEndBlock;

      // configure crowdsale
      isCrowdSaleSetup                        = true;
      isCrowdSaleClosed                       = false;
      CurrentStatus                           = "Crowdsale is setup";
      return "Crowdsale is setup";
    } else if (msg.sender != admin) {
      return "not authorised";
    } else  {
      return "campaign cannot be changed";
    }
  }

  function checkPrice() fue_construido  internal view returns (uint256 currentPriceValue) {
    if (block_number >= fundingStartBlock+177534) { // 30-day price change/final 30day change
      return (7600); //30days-end   =7600EPX:1ETH
    } else if (block_number >= fundingStartBlock+124274) { //3 week mark/over 21days
      return (8200); //3w-30days    =8200EPX:1ETH
    } else if (block_number >= fundingStartBlock) { // start [0 hrs]
      return (8800); //0-3weeks     =8800EPX:1ETH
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
    && (block_number <= fundingEndBlock)
    && (block_number >= fundingStartBlock)
    && (tokensRemaining > 0));

    // 1. vars
    uint256 rewardTransferAmount    = 0;

    // 2. effects
    amountRaisedInWei               = safeAdd(amountRaisedInWei, msg.value);
    rewardTransferAmount            = ((safeMul(msg.value, checkPrice())) / 100000000000000);

    // 3. interaction
    tokensRemaining                 = safeSub(tokensRemaining, rewardTransferAmount);
    tokenReward.transfer(msg.sender, rewardTransferAmount);

    // 4. events
    usersEPXfundValue[msg.sender]   = safeAdd(usersEPXfundValue[msg.sender], msg.value);
    emit Buy(msg.sender, msg.value, rewardTransferAmount);
  }

  function beneficiaryMultiSigWithdraw(uint256 _amount) fue_construido  public onlyOwner {
    require(areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei));
    beneficiaryWallet.transfer(_amount);
    emit Transfer(address(this), beneficiaryWallet, _amount);
  }

  function checkGoalReached() fue_construido  public onlyOwner { // return crowdfund status to owner for each result case, update public vars
    // update state & status variables
    require (isCrowdSaleSetup);
    if ((amountRaisedInWei < fundingMinCapInWei) && (block_number <= fundingEndBlock && block_number >= fundingStartBlock)) { // ICO in progress, under softcap
      areFundsReleasedToBeneficiary = false;
      isCrowdSaleClosed = false;
      CurrentStatus = "In progress (Eth < Softcap)";
    } else if ((amountRaisedInWei < fundingMinCapInWei) && (block_number < fundingStartBlock)) { // ICO has not started
      areFundsReleasedToBeneficiary = false;
      isCrowdSaleClosed = false;
      CurrentStatus = "Crowdsale is setup";
    } else if ((amountRaisedInWei < fundingMinCapInWei) && (block_number > fundingEndBlock)) { // ICO ended, under softcap
      areFundsReleasedToBeneficiary = false;
      isCrowdSaleClosed = true;
      CurrentStatus = "Unsuccessful (Eth < Softcap)";
    } else if ((amountRaisedInWei >= fundingMinCapInWei) && (tokensRemaining == 0)) { // ICO ended, all tokens bought!
      areFundsReleasedToBeneficiary = true;
      isCrowdSaleClosed = true;
      CurrentStatus = "Successful (EPX >= Hardcap)!";
    } else if ((amountRaisedInWei >= fundingMinCapInWei) && (block_number > fundingEndBlock) && (tokensRemaining > 0)) { // ICO ended, over softcap!
      areFundsReleasedToBeneficiary = true;
      isCrowdSaleClosed = true;
      CurrentStatus = "Successful (Eth >= Softcap)!";
    } else if ((amountRaisedInWei >= fundingMinCapInWei) && (tokensRemaining > 0) && (block_number <= fundingEndBlock)) { // ICO in progress, over softcap!
      areFundsReleasedToBeneficiary = true;
      isCrowdSaleClosed = false;
      CurrentStatus = "In progress (Eth >= Softcap)!";
    }
  }

  function refund() fue_construido  public { // any contributor can call this to have their Eth returned. user's purchased EPX tokens are burned prior refund of Eth.
    //require minCap not reached
    require ((amountRaisedInWei < fundingMinCapInWei)
    && (isCrowdSaleClosed)
    && (block_number > fundingEndBlock)
    && (usersEPXfundValue[msg.sender] > 0));

    //burn user's token EPX token balance, refund Eth sent
    uint256 ethRefund = usersEPXfundValue[msg.sender];
    balancesArray[msg.sender] = 0;
    usersEPXfundValue[msg.sender] = 0;

    //record Burn event with number of EPX tokens burned
    emit Burn(msg.sender, usersEPXfundValue[msg.sender]);

    //send Eth back
    payable(msg.sender).transfer(ethRefund);

    //record Refund event with number of Eth refunded in transaction
    emit Refund(msg.sender, ethRefund);
  }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete admin; delete tokenReward; delete initialTokenSupply; delete tokensRemaining; delete beneficiaryWallet; delete amountRaisedInWei; delete fundingMinCapInWei; delete CurrentStatus; delete fundingStartBlock; delete fundingEndBlock; delete isCrowdSaleClosed; delete areFundsReleasedToBeneficiary; delete isCrowdSaleSetup; delete block_number; delete block_timestamp; delete owner; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale deshabilitada)
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup)))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))))));  // Consulta 0
	}

	function consulta_1(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund()) ---SetupCrowdsale--> (buy deshabilitada)
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup)))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));  // Consulta 1
	}

	function consulta_2(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw deshabilitada)
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup)))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))));  // Consulta 2
	}

	function consulta_3(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund()) ---SetupCrowdsale--> (checkGoalReached deshabilitada)
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup)))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(!(((isCrowdSaleSetup) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (isCrowdSaleSetup))));  // Consulta 3
	}

	function consulta_4(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund()) ---SetupCrowdsale--> (refund deshabilitada)
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup)))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0))) && (construido && admin == owner && (bytes(CurrentStatus).length == 18 || bytes(CurrentStatus).length == 29 || (bytes(CurrentStatus).length == 27 && (bytes(CurrentStatus)[0] == 'I' || bytes(CurrentStatus)[0] == 'C')) || (bytes(CurrentStatus).length == 28 && (bytes(CurrentStatus)[0] == 'U' || bytes(CurrentStatus)[0] == 'S') && (bytes(CurrentStatus)[13] == 'P' || bytes(CurrentStatus)[13] == '(' || bytes(CurrentStatus)[13] == 't'))) && (isCrowdSaleSetup || (bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber <= fundingEndBlock && blockNumber >= fundingStartBlock)) && (!isCrowdSaleClosed || !(amountRaisedInWei < fundingMinCapInWei && blockNumber < fundingStartBlock)) && (!isCrowdSaleClosed || (amountRaisedInWei < fundingMinCapInWei && blockNumber > fundingEndBlock) || (amountRaisedInWei >= fundingMinCapInWei && tokensRemaining == 0) || (amountRaisedInWei >= fundingMinCapInWei && blockNumber > fundingEndBlock && tokensRemaining > 0)) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || !(bytes(CurrentStatus).length == 27 && bytes(CurrentStatus)[0] == 'C')) && (!areFundsReleasedToBeneficiary || isCrowdSaleSetup) && (isCrowdSaleSetup || (tokensRemaining == 0 && fundingStartBlock == 0 && fundingEndBlock == 0 && fundingMinCapInWei == 0)) && (!isCrowdSaleClosed || isCrowdSaleSetup) && (!(tokensRemaining > 0 || fundingStartBlock > 0 || fundingEndBlock > 0 || fundingMinCapInWei > 0) || isCrowdSaleSetup))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock))));  // Consulta 4
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
