contract SimpleAuction {
    // 
    // This is an auction where UNICEF is the beneficiary 
    //
    // The highest bidder of this auction is entiteled to Poster Number one of the worlds first Ehtereum funded movie The-Pitt-Circus Movie. 
    // The Poster is a limited editions serigraphy (numbered and signed by the artist).
    // To claim the poster the highest bidder can get in touch with the-pitts-circus.com or send the address an data-field transation to the contract of the beneficiary = 0xb23397f97715118532c8c1207F5678Ed4FbaEA6c after the auction has ended
    // 
    // 
    //
    //Parameters of the auction. Times are either
    // absolute unix timestamps (seconds since 1970-01-01)
    // or time periods in seconds.
    // 
      
    uint public auctionStart;
    uint public biddingTime;

    // Current state of the auction.
    address public highestBidder;
    address public highestBidderA;
    uint public highestBid;
    uint time;

    // Allowed withdrawals of previous bids
    mapping(address => uint) pendingReturns;
    uint pendingReturnsCount;
    address[] pendingReturnsArray;
    address[] auxArray;

    // Set to true at the end, disallows any change
    bool ended;

    // Events that will be fired on changes.
    event HighestBidIncreased(address bidder, uint amount);
    event AuctionEnded(address winner, uint amount);

    // The following is a so-called natspec comment,
    // recognizable by the three slashes.
    // It will be shown when the user is asked to
    // confirm a transaction.

    /// Create a simple auction with `_biddingTime`
    /// seconds bidding time on behalf of the
    /// beneficiary address `_beneficiary`.
    
    address payable _beneficiary;
    // UNICEF Multisig Wallet according to:
    // unicefstories.org/2017/08/04/unicef-ventures-exploring-smart-contracts/
    address payable beneficiary;
    
    function _constructor_(uint _time, uint _biddingTime, uint _auctionStart, address _highestBidderA) el_constructor public
    {
		highestBidder = address(0x0);
		pendingReturnsCount = 0;
		pendingReturnsArray = new address[](0);
		_beneficiary = payable(address(0xb23397f97715118532c8c1207F5678Ed4FbaEA6c));
        time = _time;
        beneficiary = _beneficiary;
        auctionStart = _auctionStart;
        biddingTime = _biddingTime;
        highestBidderA = _highestBidderA;
    }

    /// Bid on the auction with the value sent
    /// together with this transaction.
    /// The value will only be refunded if the
    /// auction is not won.
    function bid() fue_construido  public payable {
        // No arguments are necessary, all
        // information is already part of
        // the transaction. The keyword payable
        // is required for the function to
        // be able to receive Ether.

        // Revert the call if the bidding
        // period is over.
        require(time <= (auctionStart + biddingTime));

        // If the bid is not higher, send the
        // money back.
        require(msg.value > highestBid);

        if (highestBidder != address(0x0)) {
            // Sending back the money by simply using
            // highestBidder.send(highestBid) is a security risk
            // because it can be prevented by the caller by e.g.
            // raising the call stack to 1023. It is always safer
            // to let the recipients withdraw their money themselves.
            pendingReturns[highestBidder] += highestBid;
            pendingReturnsCount = pendingReturnsCount + 1;
            pendingReturnsArray.push(msg.sender);
        }
        highestBidder = msg.sender;
        highestBid = msg.value;
        // emit HighestBidIncreased(msg.sender, msg.value);
        //t();
    }

    /// Withdraw a bid that was overbid.
    function withdraw() fue_construido  public returns (bool) {
        //time = time + 1;
        require(pendingReturnsArray.length != 0);
        uint amount = pendingReturns[msg.sender];
        if (amount > 0) {
            // It is important to set this to zero because the recipient
            // can call this function again as part of the receiving call
            // before `send` returns.
            pendingReturns[msg.sender] = 0;
            pendingReturnsCount = pendingReturnsCount - 1;
            pendingReturnsArray = remove(msg.sender, pendingReturnsArray);

            // if (!msg.sender.send(amount)) {
            //     // No need to call throw here, just reset the amount owing
            //     pendingReturns[msg.sender] = amount;
            //     time = now;
            //     return false;
            // }
        }
        //t();
        return true;
    }
    // Users want to know when the auction ends, seconds from 1970-01-01
    function auctionEndTime() fue_construido  public view returns (uint256) {
        return auctionStart + biddingTime;
    }
    
    /// End the auction and send the highest bid
    /// to the beneficiary.
    function auctionEnd() fue_construido  public {
        // It is a good guideline to structure functions that interact
        // with other contracts (i.e. they call functions or send Ether)
        // into three phases:
        // 1. checking conditions
        // 2. performing actions (potentially changing conditions)
        // 3. interacting with other contracts
        // If these phases are mixed up, the other contract could call
        // back into the current contract and modify the state or cause
        // effects (ether payout) to be performed multiple times.
        // If functions called internally include interaction with external
        // contracts, they also have to be considered interaction with
        // external contracts.
        // 1. Conditions
        require(time >= (auctionStart + biddingTime)); // auction did not yet end
        require(!ended); // this function has already been called
        // 2. Effects
        ended = true;
        // emit AuctionEnded(highestBidder, highestBid);

        // 3. Interaction
        // beneficiary.transfer(highestBid);
        //t();
    }

    function remove(address _valueToFindAndRemove, address[] memory _array) fue_construido  public  returns(address[] memory) {

        auxArray = new address[](0); 

        for (uint i = 0; i < _array.length; i++){
            if(_array[i] != _valueToFindAndRemove)
                auxArray.push(_array[i]);
        }

        return auxArray;
    }

    function t() fue_construido  public {
        time = time + 1;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public payable {
		// (complemento) ---bid--> (No bids && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (complemento) ---bid--> (No bids && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (complemento) ---bid--> (HighestBidder = A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (complemento) ---bid--> (HighestBidder = A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (complemento) ---bid--> (HighestBidder != A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (complemento) ---bid--> (HighestBidder != A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (complemento) ---bid--> (complemento)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		bid();
		assert(!(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (complemento) ---withdraw--> (No bids && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (complemento) ---withdraw--> (No bids && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (complemento) ---withdraw--> (HighestBidder = A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (complemento) ---withdraw--> (HighestBidder = A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (complemento) ---withdraw--> (HighestBidder != A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (complemento) ---withdraw--> (HighestBidder != A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (complemento) ---withdraw--> (complemento)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		withdraw();
		assert(!(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (complemento) ---auctionEnd--> (No bids && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (complemento) ---auctionEnd--> (No bids && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (complemento) ---auctionEnd--> (HighestBidder = A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (complemento) ---auctionEnd--> (HighestBidder = A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (complemento) ---auctionEnd--> (HighestBidder != A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (complemento) ---auctionEnd--> (HighestBidder != A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (complemento) ---auctionEnd--> (complemento)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		auctionEnd();
		assert(!(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0));  // Consulta 20
	}

	function consulta_21(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (No bids && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 21
	}

	function consulta_22(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (No bids && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 22
	}

	function consulta_23(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (HighestBidder = A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 23
	}

	function consulta_24(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (HighestBidder = A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 24
	}

	function consulta_25(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (HighestBidder != A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 25
	}

	function consulta_26(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (HighestBidder != A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 26
	}

	function consulta_27(address _valueToFindAndRemove, address[] memory _array) consulta public {
		// (complemento) ---remove--> (complemento)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		remove(_valueToFindAndRemove, _array);
		assert(!(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (complemento) ---t--> (No bids && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (complemento) ---t--> (No bids && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (complemento) ---t--> (HighestBidder = A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (complemento) ---t--> (HighestBidder = A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (complemento) ---t--> (HighestBidder != A && !ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (complemento) ---t--> (HighestBidder != A && ended)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (complemento) ---t--> (complemento)
		require(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0);
		t();
		assert(!(0 + (((!ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder == address(0x0) && pendingReturnsArray.length == 0) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder == highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((!ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) + (((ended && highestBidder != address(0x0) && highestBidder != highestBidderA) && (beneficiary != address(0x0) && (highestBidder != address(0x0) || pendingReturnsCount == 0) && (!ended || time >= auctionStart + biddingTime)))?1:0) == 0));  // Consulta 34
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
