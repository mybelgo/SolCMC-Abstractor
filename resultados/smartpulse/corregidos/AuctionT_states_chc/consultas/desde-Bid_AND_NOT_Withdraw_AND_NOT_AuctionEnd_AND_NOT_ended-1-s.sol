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

	function consulta_0() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (!Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (!Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (!Bid && Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (!Bid && Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (!Bid && !Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 6
	}

	function consulta_7() consulta public payable {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Bid--> (!Bid && !Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Bid();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (!Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (!Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (!Bid && Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (!Bid && Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (!Bid && !Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---Withdraw--> (!Bid && !Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		Withdraw();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended));  // Consulta 15
	}

	function consulta_16(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 16
	}

	function consulta_17(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 17
	}

	function consulta_18(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (!Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 18
	}

	function consulta_19(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (!Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 19
	}

	function consulta_20(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (!Bid && Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 20
	}

	function consulta_21(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (!Bid && Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 21
	}

	function consulta_22(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (!Bid && !Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 22
	}

	function consulta_23(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---remove--> (!Bid && !Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		remove(_valueToFindAndRemove, _array);
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!((!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (!Bid && Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (!Bid && !Withdraw && !AuctionEnd && !ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (!Bid && Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (!Bid && Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && (pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (!Bid && !Withdraw && AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && (ended && blockNumber > (auctionStart + biddingTime)) && ended));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (Bid && !Withdraw && !AuctionEnd && !ended) ---t--> (!Bid && !Withdraw && !AuctionEnd && ended)
		require((!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime)) && !ended);
		t();
		assert(!(!(!ended && (auctionStart + biddingTime) >= blockNumber) && !(pendingReturnsCount > 0) && !(ended && blockNumber > (auctionStart + biddingTime))&& ended));  // Consulta 31
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
