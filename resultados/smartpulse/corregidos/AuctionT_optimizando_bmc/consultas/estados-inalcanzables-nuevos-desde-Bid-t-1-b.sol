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
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime)))))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (⊤) -----> (AuctionEnd()-Withdraw()-t())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (⊤) -----> (Bid()-Withdraw()-t())
		require(true);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (⊤) -----> (AuctionEnd()-Bid()-Withdraw())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!(((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (⊤) -----> (Withdraw()-t())
		require(true);
		assert(!((((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (⊤) -----> (AuctionEnd()-Withdraw())
		require(true);
		assert(!(((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime)))))) && (!(((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (⊤) -----> (Bid()-Withdraw())
		require(true);
		assert(!(((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime)))))) && (!(((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (⊤) -----> (Withdraw())
		require(true);
		assert(!((((pendingReturnsCount > 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))) && (!((((!ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime)))))) && (!((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime)))))) && (!(((true) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
