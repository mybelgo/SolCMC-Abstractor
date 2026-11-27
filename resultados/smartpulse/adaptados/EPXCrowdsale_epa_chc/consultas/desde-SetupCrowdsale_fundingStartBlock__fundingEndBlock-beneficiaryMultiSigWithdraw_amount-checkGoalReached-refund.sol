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
	modifier el_constructor { require(!construido); construido = true; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock))));  // Consulta 0
	}

	function consulta_1(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 1
	}

	function consulta_2(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 2
	}

	function consulta_3(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 3
	}

	function consulta_4(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 4
	}

	function consulta_5(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 5
	}

	function consulta_6(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 6
	}

	function consulta_7(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 7
	}

	function consulta_8(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 8
	}

	function consulta_9(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 9
	}

	function consulta_10(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 10
	}

	function consulta_11(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 11
	}

	function consulta_12(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 12
	}

	function consulta_13(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 13
	}

	function consulta_14(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 14
	}

	function consulta_15(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 15
	}

	function consulta_16(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 16
	}

	function consulta_17(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 17
	}

	function consulta_18(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 18
	}

	function consulta_19(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 19
	}

	function consulta_20(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 20
	}

	function consulta_21(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 21
	}

	function consulta_22(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 22
	}

	function consulta_23(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 23
	}

	function consulta_24(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 24
	}

	function consulta_25(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 25
	}

	function consulta_26(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 26
	}

	function consulta_27(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 27
	}

	function consulta_28(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 28
	}

	function consulta_29(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 29
	}

	function consulta_30(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 30
	}

	function consulta_31(uint256 _fundingStartBlock, uint256 _fundingEndBlock) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---SetupCrowdsale--> ()
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		SetupCrowdsale(_fundingStartBlock, _fundingEndBlock);
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 31
	}

	function consulta_32(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock))));  // Consulta 32
	}

	function consulta_33(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 33
	}

	function consulta_34(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 34
	}

	function consulta_35(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 35
	}

	function consulta_36(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 36
	}

	function consulta_37(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 37
	}

	function consulta_38(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 38
	}

	function consulta_39(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 39
	}

	function consulta_40(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 40
	}

	function consulta_41(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 41
	}

	function consulta_42(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 42
	}

	function consulta_43(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 43
	}

	function consulta_44(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 44
	}

	function consulta_45(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 45
	}

	function consulta_46(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 46
	}

	function consulta_47(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 47
	}

	function consulta_48(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 48
	}

	function consulta_49(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 49
	}

	function consulta_50(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 50
	}

	function consulta_51(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 51
	}

	function consulta_52(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 52
	}

	function consulta_53(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 53
	}

	function consulta_54(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 54
	}

	function consulta_55(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 55
	}

	function consulta_56(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 56
	}

	function consulta_57(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 57
	}

	function consulta_58(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 58
	}

	function consulta_59(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 59
	}

	function consulta_60(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 60
	}

	function consulta_61(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 61
	}

	function consulta_62(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 62
	}

	function consulta_63(uint256 _amount) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---beneficiaryMultiSigWithdraw--> ()
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		beneficiaryMultiSigWithdraw(_amount);
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 63
	}

	function consulta_64() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock))));  // Consulta 64
	}

	function consulta_65() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 65
	}

	function consulta_66() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 66
	}

	function consulta_67() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 67
	}

	function consulta_68() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 68
	}

	function consulta_69() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 69
	}

	function consulta_70() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 70
	}

	function consulta_71() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 71
	}

	function consulta_72() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 72
	}

	function consulta_73() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 73
	}

	function consulta_74() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 74
	}

	function consulta_75() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 75
	}

	function consulta_76() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 77
	}

	function consulta_78() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 78
	}

	function consulta_79() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 79
	}

	function consulta_80() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 80
	}

	function consulta_81() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 81
	}

	function consulta_82() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 82
	}

	function consulta_83() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 83
	}

	function consulta_84() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 84
	}

	function consulta_85() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 85
	}

	function consulta_86() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 86
	}

	function consulta_87() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 87
	}

	function consulta_88() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 88
	}

	function consulta_89() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 89
	}

	function consulta_90() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 90
	}

	function consulta_91() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 91
	}

	function consulta_92() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 92
	}

	function consulta_93() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 93
	}

	function consulta_94() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 94
	}

	function consulta_95() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---checkGoalReached--> ()
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		checkGoalReached();
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 95
	}

	function consulta_96() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock))));  // Consulta 96
	}

	function consulta_97() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 97
	}

	function consulta_98() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 98
	}

	function consulta_99() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 99
	}

	function consulta_100() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 100
	}

	function consulta_101() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 101
	}

	function consulta_102() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 102
	}

	function consulta_103() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 103
	}

	function consulta_104() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 104
	}

	function consulta_105() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 105
	}

	function consulta_106() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 106
	}

	function consulta_107() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 107
	}

	function consulta_108() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 108
	}

	function consulta_109() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 109
	}

	function consulta_110() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 110
	}

	function consulta_111() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 111
	}

	function consulta_112() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 112
	}

	function consulta_113() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 113
	}

	function consulta_114() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 114
	}

	function consulta_115() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 115
	}

	function consulta_116() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 116
	}

	function consulta_117() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 117
	}

	function consulta_118() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 118
	}

	function consulta_119() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 119
	}

	function consulta_120() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 120
	}

	function consulta_121() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 121
	}

	function consulta_122() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 122
	}

	function consulta_123() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 123
	}

	function consulta_124() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 124
	}

	function consulta_125() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 125
	}

	function consulta_126() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 126
	}

	function consulta_127() consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---refund--> ()
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		refund();
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 127
	}

	function consulta_128(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock))));  // Consulta 128
	}

	function consulta_129(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 129
	}

	function consulta_130(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 130
	}

	function consulta_131(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 131
	}

	function consulta_132(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 132
	}

	function consulta_133(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 133
	}

	function consulta_134(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 134
	}

	function consulta_135(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (buy()-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))))));  // Consulta 135
	}

	function consulta_136(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 136
	}

	function consulta_137(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 137
	}

	function consulta_138(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 138
	}

	function consulta_139(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 139
	}

	function consulta_140(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 140
	}

	function consulta_141(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 141
	}

	function consulta_142(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 142
	}

	function consulta_143(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 143
	}

	function consulta_144(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (checkGoalReached()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 144
	}

	function consulta_145(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 145
	}

	function consulta_146(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 146
	}

	function consulta_147(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (buy()-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 147
	}

	function consulta_148(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (buy()-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 148
	}

	function consulta_149(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 149
	}

	function consulta_150(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 150
	}

	function consulta_151(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 151
	}

	function consulta_152(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 152
	}

	function consulta_153(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 153
	}

	function consulta_154(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (refund())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 154
	}

	function consulta_155(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (checkGoalReached())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 155
	}

	function consulta_156(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (beneficiaryMultiSigWithdraw(_amount))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 156
	}

	function consulta_157(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (buy())
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 157
	}

	function consulta_158(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 158
	}

	function consulta_159(uint avance_numero, uint avance_tiempo) consulta public {
		// (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-beneficiaryMultiSigWithdraw(_amount)-checkGoalReached()-refund()) ---_tiempo_--> ()
		require(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei)))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (block_number <= fundingEndBlock) && (block_number >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (block_number > fundingEndBlock)))));  // Consulta 159
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
