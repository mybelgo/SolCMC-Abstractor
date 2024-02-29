contract SimpleAuction {
	uint public auctionStart;
	uint public biddingTime;
	address payable beneficiary;
	address public highestBidder;
	uint public highestBid;
	mapping(address => uint) pendingReturns;
	bool ended;
	
	event HighestBidIncreased(address bidder, uint amount);
	event AuctionEnded(address winner, uint amount);
	
	
	function _constructor_() el_constructor public {
		beneficiary = payable(address(0xb23397f97715118532c8c1207F5678Ed4FbaEA6c));
		auctionStart = block_timestamp;
		biddingTime = 2587587;
	}
	
	
	function bid() public payable {
		require(block_timestamp <= auctionEndTime());
		
		if (msg.value <= highestBid) { revert(); }
		
		if (highestBidder != address(0x0)) {
			pendingReturns[highestBidder] += highestBid;
		}
		highestBidder = msg.sender;
		highestBid = msg.value;
		emit HighestBidIncreased(msg.sender, msg.value);
	}
	
	
	function withdraw() public returns (bool) {
		uint amount = pendingReturns[msg.sender];
		if (amount > 0) {
			pendingReturns[msg.sender] = 0;
			if (!payable(msg.sender).send(amount)) {
				pendingReturns[msg.sender] = amount;
				return false;
			}
		}
		return true;
	}
	
	
	function auctionEnd() public {
		require(block_timestamp >= auctionEndTime());
		require(!ended);
		
		ended = true;
		emit AuctionEnded(highestBidder, highestBid);
		beneficiary.transfer(highestBid);
	}
	
	
	function auctionEndTime() public view returns (uint256) {
		return auctionStart + biddingTime;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0() consulta public payable {
		// (bid-withdraw) ---bid--> (bid-withdraw)
		require(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended))));
		bid();
		assert(!(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (bid-withdraw) ---withdraw--> (bid-withdraw)
		require(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended))));
		withdraw();
		assert(!(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended)))));  // Consulta 1
	}

	function consulta_2(uint avance_numero, uint avance_tiempo) consulta public {
		// (bid-withdraw) ---_tiempo_--> (bid-withdraw-auctionEnd)
		require(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((block_timestamp <= auctionEndTime())) && (true || true) && ((block_timestamp >= auctionEndTime()) && (!ended))));  // Consulta 2
	}

	function consulta_3(uint avance_numero, uint avance_tiempo) consulta public {
		// (bid-withdraw) ---_tiempo_--> (withdraw-auctionEnd)
		require(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((true || true) && ((block_timestamp >= auctionEndTime()) && (!ended)) && (!((block_timestamp <= auctionEndTime())))));  // Consulta 3
	}

	function consulta_4(uint avance_numero, uint avance_tiempo) consulta public {
		// (bid-withdraw) ---_tiempo_--> (bid-withdraw)
		require(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended)))));  // Consulta 4
	}

	function consulta_5(uint avance_numero, uint avance_tiempo) consulta public {
		// (bid-withdraw) ---_tiempo_--> (withdraw)
		require(((block_timestamp <= auctionEndTime())) && (true || true) && (!((block_timestamp >= auctionEndTime()) && (!ended))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((true || true) && (!((block_timestamp <= auctionEndTime()))) && (!((block_timestamp >= auctionEndTime()) && (!ended)))));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
