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
	modifier el_constructor { require(!construido); construido = true; delete auctionStart; delete biddingTime; delete beneficiary; delete ended; delete highestBidder; delete highestBid; delete pendingReturnsCount; delete blockNumber; _; }

	function consulta_0() consulta public payable {
		// (Bid()-Withdraw()-t()) ---Bid--> (AuctionEnd()-Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Bid();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (Bid()-Withdraw()-t()) ---Bid--> (Bid()-Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Bid();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (Bid()-Withdraw()-t()) ---Bid--> (Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Bid();
		assert(!((((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Bid()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Bid()-Withdraw()-t()) ---Withdraw--> (Bid()-Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Bid()-Withdraw()-t()) ---Withdraw--> (AuctionEnd()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Withdraw();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((true))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Bid()-Withdraw()-t()) ---Withdraw--> (Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Withdraw();
		assert(!((((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Bid()-Withdraw()-t()) ---Withdraw--> (Bid()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Withdraw();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Bid()-Withdraw()-t()) ---Withdraw--> (t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		Withdraw();
		assert(!((((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber))))) && (!(((pendingReturnsCount > 0))))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Bid()-Withdraw()-t()) ---t--> (AuctionEnd()-Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		t();
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Bid()-Withdraw()-t()) ---t--> (Bid()-Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		t();
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))))))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (Bid()-Withdraw()-t()) ---t--> (Withdraw()-t())
		require(((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))));
		t();
		assert(!((((pendingReturnsCount > 0))) && (((true))) && (!((((!ended && blockNumber > (auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)))))));  // Consulta 11
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
