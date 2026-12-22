// https://github.com/j-godoy/PASCo/blob/main/Contracts/AuctionTime_Fix.sol

// bugs:
// 1. Auction can never end
// 2. highest bidder can never be refunded their highest bid

contract Auction {
    uint auctionStart;
    uint biddingTime;
    address payable beneficiary;

    bool ended;
    address payable highestBidder;
    uint highestBid;
    mapping(address => uint) pendingReturns;
    uint pendingReturnsCount;
    uint blockNumber;

    function _constructor_(uint _auctionStart, uint _biddingTime, address payable _beneficiary,  uint _blockNumber) el_constructor public {
		ended = false;
		highestBidder = payable(address(0x0));
		highestBid = 0;
		pendingReturnsCount = 0;
        auctionStart = _auctionStart;
        biddingTime = _biddingTime;
        beneficiary = _beneficiary;
        blockNumber = _blockNumber;
    }

    function Bid() fue_construido  public payable {
        uint end = auctionStart + biddingTime;
        if(end < blockNumber || ended) {
            revert();
        }
        else {
            if(msg.value <= highestBid) {
                revert();
            }
            else {
                if (highestBidder != address(0x0) && pendingReturns[highestBidder] == 0) {
                    pendingReturnsCount += 1;
                }
                pendingReturns[highestBidder] += highestBid;
                highestBidder = payable(msg.sender);
                highestBid = msg.value;
            }
        }
        t();
    }

    function Withdraw() fue_construido  public {
        if(pendingReturns[msg.sender] != 0 && pendingReturnsCount > 0) {
            uint pr = pendingReturns[msg.sender];
            pendingReturns[msg.sender] = 0;
            pendingReturnsCount -= 1;
            //msg.sender.transfer(pr);
            t();
        }
        else {
            revert();
        }
        
    }

    function AuctionEnd() fue_construido  public {
        uint end = auctionStart + biddingTime;

        //!ended is a bug
        if(blockNumber <= end || !ended) {
            revert();
        }
        else {
            ended = true;
            //beneficiary.transfer(highestBid);
        }
        t();
    }

    function t() fue_construido  public {
        blockNumber = blockNumber + 1;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-Bid()-Withdraw()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true));  // Consulta 0
	}

	function consulta_1(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-Withdraw()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 1
	}

	function consulta_2(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-Bid()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!(((pendingReturnsCount > 0))))));  // Consulta 2
	}

	function consulta_3(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (Bid()-Withdraw()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 3
	}

	function consulta_4(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-Bid()-Withdraw())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!true)));  // Consulta 4
	}

	function consulta_5(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 5
	}

	function consulta_6(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (Withdraw()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!((((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 6
	}

	function consulta_7(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-Withdraw())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 7
	}

	function consulta_8(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (Bid()-t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 8
	}

	function consulta_9(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd()-Bid())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 9
	}

	function consulta_10(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (Bid()-Withdraw())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!true)));  // Consulta 10
	}

	function consulta_11(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (t())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 11
	}

	function consulta_12(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (AuctionEnd())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 12
	}

	function consulta_13(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (Withdraw())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 13
	}

	function consulta_14(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> (Bid())
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 14
	}

	function consulta_15(uint _auctionStart, uint _biddingTime, address payable _beneficiary, uint _blockNumber) consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_(_auctionStart, _biddingTime, _beneficiary, _blockNumber);
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
