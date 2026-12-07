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

	function consulta_0() consulta public {
		// (⊤) -----> (AuctionEnd()-Bid()-Withdraw()-t())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (⊤) -----> (AuctionEnd()-Withdraw()-t())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (⊤) -----> (AuctionEnd()-Bid()-t())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!(((pendingReturnsCount > 0))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (⊤) -----> (Bid()-Withdraw()-t())
		require(true);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (⊤) -----> (AuctionEnd()-Bid()-Withdraw())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!true)));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (⊤) -----> (AuctionEnd()-t())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (⊤) -----> (Withdraw()-t())
		require(true);
		assert(!((((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (⊤) -----> (AuctionEnd()-Withdraw())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (⊤) -----> (Bid()-t())
		require(true);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (⊤) -----> (AuctionEnd()-Bid())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (⊤) -----> (Bid()-Withdraw())
		require(true);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!true)));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (⊤) -----> (t())
		require(true);
		assert(!(true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (⊤) -----> (AuctionEnd())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (⊤) -----> (Withdraw())
		require(true);
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (⊤) -----> (Bid())
		require(true);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (⊤) -----> ()
		require(true);
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
