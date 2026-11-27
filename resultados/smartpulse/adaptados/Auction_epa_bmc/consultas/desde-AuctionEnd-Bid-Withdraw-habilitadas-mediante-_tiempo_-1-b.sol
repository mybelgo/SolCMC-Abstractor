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

	function consulta_0(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (Bid deshabilitada)
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(!((((!ended && (auctionStart + biddingTime) >= blockNumber))))));  // Consulta 0
	}

	function consulta_1(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (Withdraw deshabilitada)
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(!(((pendingReturnsCount > 0)))));  // Consulta 1
	}

	function consulta_2(uint avance_numero, uint avance_tiempo) consulta public {
		// (AuctionEnd()-Bid()-Withdraw()) ---_tiempo_--> (AuctionEnd deshabilitada)
		require(((((!ended && blockNumber > (auctionStart + biddingTime))))) && ((((!ended && (auctionStart + biddingTime) >= blockNumber)))) && (((pendingReturnsCount > 0))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(!((((!ended && blockNumber > (auctionStart + biddingTime)))))));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
