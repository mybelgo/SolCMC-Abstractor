// https://github.com/j-godoy/PASCo/blob/main/Contracts/EPXCrowdsale.sol

/**
 *Submitted for verification at Etherscan.io on 2018-03-03
*/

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

contract owned {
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
  // mapping(address => uint256) balancesArray;
  mapping(address => uint256) usersEPXfundValue;
  uint usersEPXfundValueCount;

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
    admin = msg.sender;
    CurrentStatus = "Crowdsale deployed to chain";
    blockNumber = _blockNumber;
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
	&& (!(beneficiaryWallet != address(0x0)))) {
      // init addresses
      beneficiaryWallet                       = payable(address(0x7A29e1343c6a107ce78199F1b3a1d2952efd77bA));
      tokenReward                             = StandardToken(address(0x35BAA72038F127f9f8C8f9B491049f64f377914d));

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
    if (blockNumber >= fundingStartBlock+177534) { // 30-day price change/final 30day change
      return (7600); //30days-end   =7600EPX:1ETH
    } else if (blockNumber >= fundingStartBlock+124274) { //3 week mark/over 21days
      return (8200); //3w-30days    =8200EPX:1ETH
    } else if (blockNumber >= fundingStartBlock) { // start [0 hrs]
      return (8800); //0-3weeks     =8800EPX:1ETH
    }
  }

  // receive() fue_construido  external payable {
  //   buy();
  // }
  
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
    // rewardTransferAmount            = ((safeAdd(msg.value, checkPrice())));
    rewardTransferAmount            = ((safeMul(msg.value, checkPrice())) / 100000000000000);

    // 3. interaction
    tokensRemaining                 = safeSub(tokensRemaining, rewardTransferAmount);
    tokenReward.transfer(msg.sender, rewardTransferAmount);

    // 4. events
    if (usersEPXfundValue[msg.sender] == 0) {
      usersEPXfundValueCount = usersEPXfundValueCount + 1;
    }
    usersEPXfundValue[msg.sender]   = safeAdd(usersEPXfundValue[msg.sender], msg.value);
    //emit Buy(msg.sender, msg.value, rewardTransferAmount);
  }

  // function beneficiaryMultiSigWithdraw(uint256 _amount) internal onlyOwner {
  //   require(areFundsReleasedToBeneficiary && (amountRaisedInWei >= fundingMinCapInWei));
  //   beneficiaryWallet.transfer(_amount);
  //   //emit Transfer(address(this), beneficiaryWallet, _amount);
  // }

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
  }

  function refund() fue_construido  public { // any contributor can call this to have their Eth returned. user's purchased EPX tokens are burned prior refund of Eth.
    //require minCap not reached
    require ((amountRaisedInWei < fundingMinCapInWei)
    && (isCrowdSaleClosed)
    && (blockNumber > fundingEndBlock)
    && (usersEPXfundValue[msg.sender] > 0) && usersEPXfundValueCount > 0);

    // //burn user's token EPX token balance, refund Eth sent
    uint256 ethRefund = usersEPXfundValue[msg.sender];
    // balancesArray[msg.sender] = 0;
    usersEPXfundValue[msg.sender] = 0;
    usersEPXfundValueCount = usersEPXfundValueCount - 1;

  //   //record Burn event with number of EPX tokens burned
  //  emit Burn(msg.sender, usersEPXfundValue[msg.sender]);

  //   //send Eth back
  //   msg.sender.transfer(ethRefund);

  //   //record Refund event with number of Eth refunded in transaction
  //   emit Refund(msg.sender, ethRefund);
  }

  function t() fue_construido  public {
    blockNumber = blockNumber + 1;
  }


	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!true)));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 6
	}

	function consulta_7() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 7
	}

	function consulta_8() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 8
	}

	function consulta_9() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!true)));  // Consulta 9
	}

	function consulta_10() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 10
	}

	function consulta_11() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 11
	}

	function consulta_12() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 12
	}

	function consulta_13() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 13
	}

	function consulta_14() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 14
	}

	function consulta_15() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 15
	}

	function consulta_16() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 16
	}

	function consulta_17() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 17
	}

	function consulta_18() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 18
	}

	function consulta_19() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 19
	}

	function consulta_20() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 20
	}

	function consulta_21() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 21
	}

	function consulta_22() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 22
	}

	function consulta_23() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 23
	}

	function consulta_24() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 24
	}

	function consulta_25() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 25
	}

	function consulta_26() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 26
	}

	function consulta_27() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 27
	}

	function consulta_28() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 28
	}

	function consulta_29() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 29
	}

	function consulta_30() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 30
	}

	function consulta_31() consulta public payable {
		// (buy()-checkGoalReached()-refund()-t()) ---buy--> ()
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		buy();
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!true)));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!true)));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 59
	}

	function consulta_60() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 60
	}

	function consulta_61() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 61
	}

	function consulta_62() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 62
	}

	function consulta_63() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---checkGoalReached--> ()
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		checkGoalReached();
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 63
	}

	function consulta_64() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true));  // Consulta 64
	}

	function consulta_65() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 65
	}

	function consulta_66() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 66
	}

	function consulta_67() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 67
	}

	function consulta_68() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 68
	}

	function consulta_69() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!true)));  // Consulta 69
	}

	function consulta_70() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 70
	}

	function consulta_71() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 71
	}

	function consulta_72() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 72
	}

	function consulta_73() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!true)));  // Consulta 73
	}

	function consulta_74() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 74
	}

	function consulta_75() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 75
	}

	function consulta_76() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 77
	}

	function consulta_78() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 78
	}

	function consulta_79() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 79
	}

	function consulta_80() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 80
	}

	function consulta_81() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 81
	}

	function consulta_82() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 82
	}

	function consulta_83() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 83
	}

	function consulta_84() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 84
	}

	function consulta_85() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 85
	}

	function consulta_86() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 86
	}

	function consulta_87() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 87
	}

	function consulta_88() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 88
	}

	function consulta_89() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 89
	}

	function consulta_90() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 90
	}

	function consulta_91() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 91
	}

	function consulta_92() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 92
	}

	function consulta_93() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 93
	}

	function consulta_94() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 94
	}

	function consulta_95() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---refund--> ()
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		refund();
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 95
	}

	function consulta_96() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true));  // Consulta 96
	}

	function consulta_97() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))))));  // Consulta 97
	}

	function consulta_98() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 98
	}

	function consulta_99() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 99
	}

	function consulta_100() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 100
	}

	function consulta_101() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!true)));  // Consulta 101
	}

	function consulta_102() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (checkGoalReached()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)))));  // Consulta 102
	}

	function consulta_103() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 103
	}

	function consulta_104() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 104
	}

	function consulta_105() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!true)));  // Consulta 105
	}

	function consulta_106() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 106
	}

	function consulta_107() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 107
	}

	function consulta_108() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 108
	}

	function consulta_109() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 109
	}

	function consulta_110() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 110
	}

	function consulta_111() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 111
	}

	function consulta_112() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (refund()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup)))));  // Consulta 112
	}

	function consulta_113() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (checkGoalReached()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 113
	}

	function consulta_114() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (checkGoalReached()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!true)));  // Consulta 114
	}

	function consulta_115() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 115
	}

	function consulta_116() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 116
	}

	function consulta_117() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy()-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 117
	}

	function consulta_118() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && true && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 118
	}

	function consulta_119() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 119
	}

	function consulta_120() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 120
	}

	function consulta_121() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock)-buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && ((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 121
	}

	function consulta_122() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (t())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)))));  // Consulta 122
	}

	function consulta_123() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (refund())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!true)));  // Consulta 123
	}

	function consulta_124() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (checkGoalReached())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 124
	}

	function consulta_125() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (buy())
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 125
	}

	function consulta_126() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> (SetupCrowdsale(_fundingStartBlock, _fundingEndBlock))
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!(((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0)))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 126
	}

	function consulta_127() consulta public {
		// (buy()-checkGoalReached()-refund()-t()) ---t--> ()
		require(((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0)) && (((isCrowdSaleSetup)) && (isCrowdSaleSetup)) && (((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0)) && true && (!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))));
		t();
		assert(!((!((((!isCrowdSaleSetup && !(beneficiaryWallet != address(0x0))))))) && (!((((tokensRemaining > 0 && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock)))) && (blockNumber <= fundingEndBlock) && (blockNumber >= fundingStartBlock) && (tokensRemaining > 0))) && (!(((isCrowdSaleSetup)) && (isCrowdSaleSetup))) && (!(((((amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount != 0)))) && (amountRaisedInWei < fundingMinCapInWei) && (isCrowdSaleClosed) && (blockNumber > fundingEndBlock) && (usersEPXfundValueCount > 0))) && (!true)));  // Consulta 127
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
