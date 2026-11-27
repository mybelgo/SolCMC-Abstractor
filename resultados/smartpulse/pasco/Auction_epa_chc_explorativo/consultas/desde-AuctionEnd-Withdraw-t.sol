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
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Bid()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Bid()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!(((pendingReturnsCount > 0))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (Bid()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!true)));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!((((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (Bid()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!true)));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---Withdraw--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		Withdraw();
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-Bid()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-Bid()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!(((pendingReturnsCount > 0))))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (Bid()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!true)));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!((((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (Bid()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!true)));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---AuctionEnd--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		AuctionEnd();
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-Bid()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-Bid()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!(((pendingReturnsCount > 0))))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (Bid()-Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!true)));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (Withdraw()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!((((pendingReturnsCount > 0))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (Bid()-t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!true)));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (t())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(true && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!true)));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (AuctionEnd()-Withdraw()-t()) ---t--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && true && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));
		t();
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0)))) && (!true)));  // Consulta 47
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
