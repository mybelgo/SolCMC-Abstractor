// https://github.com/j-godoy/PASCo/blob/main/Contracts/SimpleAuctionT.sol

/**
 *Submitted for verification at Etherscan.io on 2017-08-04
*/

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
            if (pendingReturns[highestBidder] == 0){
                pendingReturnsCount += 1;
            }
            pendingReturns[highestBidder] += highestBid;
        }
        highestBidder = msg.sender;
        highestBid = msg.value;
        // emit HighestBidIncreased(msg.sender, msg.value);
        //t();
    }

    /// Withdraw a bid that was overbid.
    function withdraw() fue_construido  public returns (bool) {
        require(pendingReturnsCount > 0);
        uint amount = pendingReturns[msg.sender];
        if (amount > 0) {
            // It is important to set this to zero because the recipient
            // can call this function again as part of the receiving call
            // before `send` returns.
            pendingReturns[msg.sender] = 0;
            pendingReturnsCount = pendingReturnsCount - 1;
            // pendingReturnsArray = remove(msg.sender, pendingReturnsArray);

            // if (!msg.sender.send(amount)) {
            //     // No need to call throw here, just reset the amount owing
            //     pendingReturns[msg.sender] = amount;
            //     return false;
            // }
        }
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
    }

    function t() fue_construido  public {
        time = time + 1;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0))));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)))));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!true)));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!(true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 6
	}

	function consulta_7() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 7
	}

	function consulta_8() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 8
	}

	function consulta_9() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd()-bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 9
	}

	function consulta_10() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true)));  // Consulta 10
	}

	function consulta_11() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!(true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 11
	}

	function consulta_12() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (auctionEnd())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 12
	}

	function consulta_13() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 13
	}

	function consulta_14() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> (bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 14
	}

	function consulta_15() consulta public payable {
		// (auctionEnd()-bid()-t()-withdraw()) ---bid--> ()
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		bid();
		assert(!((!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!true)));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!(true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd()-bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true)));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!(true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (auctionEnd())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> (bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---withdraw--> ()
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		withdraw();
		assert(!((!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0))));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!true)));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!(true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd()-bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true)));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!(true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (auctionEnd())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> (bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---auctionEnd--> ()
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		auctionEnd();
		assert(!((!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0))));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (bid()-t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)))));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!true)));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && true && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (t()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!(true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))))));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (bid()-t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd()-bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (bid()-withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true)));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (t())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!(true && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 59
	}

	function consulta_60() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (auctionEnd())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 60
	}

	function consulta_61() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (withdraw())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true)));  // Consulta 61
	}

	function consulta_62() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> (bid())
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && (!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 62
	}

	function consulta_63() consulta public {
		// (auctionEnd()-bid()-t()-withdraw()) ---t--> ()
		require((((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended)) && (((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime))) && true && (((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)));
		t();
		assert(!((!(((!ended && time >= (auctionStart + biddingTime))) && (time >= (auctionStart + biddingTime)) && (!ended))) && (!(((time <= (auctionStart + biddingTime))) && (time <= (auctionStart + biddingTime)))) && (!true) && (!(((pendingReturnsCount > 0)) && (pendingReturnsCount > 0)))));  // Consulta 63
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
