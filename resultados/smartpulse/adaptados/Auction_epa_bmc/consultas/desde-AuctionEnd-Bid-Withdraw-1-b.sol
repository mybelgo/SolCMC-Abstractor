pragma solidity 0.8.23;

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

    function _constructor_(uint _auctionStart, uint _biddingTime, address payable _beneficiary) el_constructor public {
		ended = false;
		highestBidder = payable(address(0));
		highestBid = 0;
        auctionStart = _auctionStart;
        biddingTime = _biddingTime;
        beneficiary = _beneficiary;
    }

    function Bid() fue_construido  public payable {
        uint end = auctionStart + biddingTime;
        if(end < block_number || ended) {
            revert();
        }
        else {
            if(msg.value <= highestBid) {
                revert();
            }
            else {
                pendingReturns[highestBidder] += highestBid; 
                highestBidder = payable(msg.sender);
                highestBid = msg.value;
            }
        }
    }

    function Withdraw() fue_construido  public {
        if(pendingReturns[msg.sender] != 0) {
            uint pr = pendingReturns[msg.sender];
            pendingReturns[msg.sender] = 0;
            payable(msg.sender).transfer(pr);
        }
        else {
            revert();
        }
    }

    function AuctionEnd() fue_construido  public {
        uint end = auctionStart + biddingTime;

        //!ended is a bug
        if(block_number <= end || !ended) {
            revert();
        }
        else {
            ended = true;
            beneficiary.transfer(highestBid);
        }
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete auctionStart; delete biddingTime; delete beneficiary; delete ended; delete highestBidder; delete highestBid; delete block_number; delete block_timestamp; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0)))));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0))))));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 6
	}

	function consulta_7() consulta public payable {
		// (AuctionEnd()-Bid()-Withdraw()) ---Bid--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Bid();
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0)))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0))))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---Withdraw--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		Withdraw();
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0)))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0))))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---AuctionEnd--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		AuctionEnd();
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 23
	}

	function consulta_24(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (AuctionEnd()-Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0)))));  // Consulta 24
	}

	function consulta_25(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (AuctionEnd()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 25
	}

	function consulta_26(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (AuctionEnd()-Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!(((pendingReturnsCount > 0))))));  // Consulta 26
	}

	function consulta_27(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (Bid()-Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 27
	}

	function consulta_28(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (AuctionEnd())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 28
	}

	function consulta_29(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (Withdraw())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((((pendingReturnsCount > 0))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 29
	}

	function consulta_30(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (Bid())
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 30
	}

	function consulta_31(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> ()
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 31
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
