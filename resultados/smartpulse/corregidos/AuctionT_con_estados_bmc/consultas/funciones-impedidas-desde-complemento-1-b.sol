contract Auction {
    uint auctionStart;
    uint biddingTime;
    address payable beneficiary;

    bool ended;
    address payable highestBidder;
    address payable A;
    uint highestBid;
    mapping(address => uint) pendingReturns;
    address[] pendingReturnsArray;
    address[] auxArray;
    uint pendingReturnsCount;
    uint blockNumber;

    function _constructor_(uint _auctionStart, uint _biddingTime, address payable _beneficiary, address payable payable_a,  uint _blockNumber) el_constructor public {
		ended = false;
		highestBidder = payable(address(0x0));
		A = payable(address(0x0));
		highestBid = 0;
		pendingReturnsArray = new address[](0);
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
                pendingReturns[highestBidder] += highestBid;
                pendingReturnsCount = 2;
                if (highestBidder != address(0x0)) {
                    pendingReturnsArray.push(highestBidder);
                }
                highestBidder = payable(msg.sender);
                highestBid = msg.value;
            }
        }
        // t();
    }

    function Withdraw() fue_construido  public {
        if(pendingReturns[msg.sender] != 0 && pendingReturnsArray.length != 0) {
            uint pr = pendingReturns[msg.sender];
            pendingReturns[msg.sender] = 0;
            pendingReturnsCount = pendingReturnsCount - 1;
            pendingReturnsArray = remove(msg.sender, pendingReturnsArray);
            //msg.sender.transfer(pr);  
        }
        else {
            revert();
        }
        // t();
    }

    function remove(address _valueToFindAndRemove, address[] memory _array) fue_construido  public returns(address[] memory) {

        auxArray = new address[](0); 

        for (uint i = 0; i < _array.length; i++){
             if(_array[i] != _valueToFindAndRemove) 
                auxArray.push(_array[i]);
        }

        return auxArray;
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
        // t();
    }

    function t() fue_construido  public {
        blockNumber = blockNumber + 1;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (complemento) -----> (Bid habilitada)
		require(0 + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) == 0);
		assert(!((((!ended && (auctionStart + biddingTime) >= blockNumber)) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (complemento) -----> (Withdraw habilitada)
		require(0 + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) == 0);
		assert(!(((pendingReturnsArray.length != 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))));  // Consulta 1
	}

	function consulta_2(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) -----> (remove habilitada)
		require(0 + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) == 0);
		assert(!(true || true));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (complemento) -----> (AuctionEnd habilitada)
		require(0 + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) == 0);
		assert(!((((ended && blockNumber > (auctionStart + biddingTime))) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (complemento) -----> (t habilitada)
		require(0 + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + ((((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) + (((!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended) && (beneficiary != address(0x0) && (highestBidder != address(0x0)) == (highestBid > 0) && (!(pendingReturnsCount > 1 && !ended && !(auctionStart + biddingTime < blockNumber)) || (highestBid > 0)) && (!(pendingReturnsCount > 1) || (highestBid > 0)) && (!(ended == true) || (blockNumber > auctionStart + biddingTime))))?1:0) == 0);
		assert(!(true || true));  // Consulta 4
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
