// https://docs.soliditylang.org/en/v0.8.13/solidity-by-example.html#safe-remote-purchase

// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.4;
contract Purchase {
    uint public value;
    address payable public seller;
    address payable public buyer;

    enum State { Created, Locked, Release, Inactive }
    // The state variable has a default value of the first member, `State.created`
    State public state;

    modifier condition(bool condition_) {
        require(condition_);
        _;
    }

    /// Only the buyer can call this function.
    error OnlyBuyer();
    /// Only the seller can call this function.
    error OnlySeller();
    /// The function cannot be called at the current state.
    error InvalidState();
    /// The provided value has to be even.
    error ValueNotEven();

    modifier onlyBuyer() {
        if (msg.sender != buyer)
            revert();
        _;
    }

    modifier onlySeller() {
        if (msg.sender != seller)
            revert();
        _;
    }

    modifier inState(State state_) {
        if (state != state_)
            revert();
        _;
    }

    event Aborted();
    event PurchaseConfirmed();
    event ItemReceived();
    event SellerRefunded();

    // Ensure that `msg.value` is an even number.
    // Division will truncate if it is an odd number.
    // Check via multiplication that it wasn't an odd number.
    function _constructor_() el_constructor public payable {
        seller = payable(msg.sender);
        value = msg.value / 2;
        if ((2 * value) != msg.value)
            revert();
    }

    /// Abort the purchase and reclaim the ether.
    /// Can only be called by the seller before
    /// the contract is locked.
    function abort() fue_construido 
        public
        onlySeller
        inState(State.Created)
    {
        emit Aborted();
        state = State.Inactive;
        // We use transfer here directly. It is
        // reentrancy-safe, because it is the
        // last call in this function and we
        // already changed the state.
        seller.transfer(address(this).balance);
    }

    /// Confirm the purchase as buyer.
    /// Transaction has to include `2 * value` ether.
    /// The ether will be locked until confirmReceived
    /// is called.
    function confirmPurchase() fue_construido 
        public
        inState(State.Created)
        condition(msg.value == (2 * value))
        payable
    {
        emit PurchaseConfirmed();
        buyer = payable(msg.sender);
        state = State.Locked;
    }

    /// Confirm that you (the buyer) received the item.
    /// This will release the locked ether.
    function confirmReceived() fue_construido 
        public
        onlyBuyer
        inState(State.Locked)
    {
        emit ItemReceived();
        // It is important to change the state first because
        // otherwise, the contracts called using `send` below
        // can call in again here.
        state = State.Release;

        buyer.transfer(value);
    }

    /// This function refunds the seller, i.e.
    /// pays back the locked funds of the seller.
    function refundSeller() fue_construido 
        public
        onlySeller
        inState(State.Release)
    {
        emit SellerRefunded();
        // It is important to change the state first because
        // otherwise, the contracts called using `send` below
        // can call in again here.
        state = State.Inactive;

        seller.transfer(3 * value);
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-confirmPurchase()-confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (((state == State.Locked))) && (((state == State.Release)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (confirmPurchase()-confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (((state == State.Release))) && (!(((state == State.Created))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (((state == State.Release))) && (!(((state == State.Created))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-confirmPurchase()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (((state == State.Release))) && (!(((state == State.Locked))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-confirmPurchase()-confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (((state == State.Locked))) && (!(((state == State.Release))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Locked))) && (((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Created))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (confirmPurchase()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Locked))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (confirmPurchase()-confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (!(((state == State.Created)))) && (!(((state == State.Release))))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Locked))))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (!(((state == State.Created)))) && (!(((state == State.Release))))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort()-confirmPurchase())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Created)))) && (!(((state == State.Locked))))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Locked))) && (!(((state == State.Created)))) && (!(((state == State.Created)))) && (!(((state == State.Release))))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (confirmPurchase())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (!(((state == State.Created)))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (abort()-confirmPurchase()) ---abort--> (abort())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((((state == State.Created))) && (!(((state == State.Created)))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (abort()-confirmPurchase()) ---abort--> ()
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		abort();
		assert(!((!(((state == State.Created)))) && (!(((state == State.Created)))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 15
	}

	function consulta_16() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-confirmPurchase()-confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (((state == State.Locked))) && (((state == State.Release)))));  // Consulta 16
	}

	function consulta_17() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (confirmPurchase()-confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (((state == State.Release))) && (!(((state == State.Created))))));  // Consulta 17
	}

	function consulta_18() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (((state == State.Release))) && (!(((state == State.Created))))));  // Consulta 18
	}

	function consulta_19() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-confirmPurchase()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (((state == State.Release))) && (!(((state == State.Locked))))));  // Consulta 19
	}

	function consulta_20() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-confirmPurchase()-confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (((state == State.Locked))) && (!(((state == State.Release))))));  // Consulta 20
	}

	function consulta_21() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (confirmReceived()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Locked))) && (((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Created))))));  // Consulta 21
	}

	function consulta_22() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (confirmPurchase()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Locked))))));  // Consulta 22
	}

	function consulta_23() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (confirmPurchase()-confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (!(((state == State.Created)))) && (!(((state == State.Release))))));  // Consulta 23
	}

	function consulta_24() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Locked))))));  // Consulta 24
	}

	function consulta_25() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Locked))) && (!(((state == State.Created)))) && (!(((state == State.Release))))));  // Consulta 25
	}

	function consulta_26() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort()-confirmPurchase())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 26
	}

	function consulta_27() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (refundSeller())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Release))) && (!(((state == State.Created)))) && (!(((state == State.Created)))) && (!(((state == State.Locked))))));  // Consulta 27
	}

	function consulta_28() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (confirmReceived())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Locked))) && (!(((state == State.Created)))) && (!(((state == State.Created)))) && (!(((state == State.Release))))));  // Consulta 28
	}

	function consulta_29() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (confirmPurchase())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (!(((state == State.Created)))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 29
	}

	function consulta_30() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> (abort())
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((((state == State.Created))) && (!(((state == State.Created)))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 30
	}

	function consulta_31() consulta public payable {
		// (abort()-confirmPurchase()) ---confirmPurchase--> ()
		require((((state == State.Created))) && (((state == State.Created))) && (!(((state == State.Locked)))) && (!(((state == State.Release)))));
		confirmPurchase();
		assert(!((!(((state == State.Created)))) && (!(((state == State.Created)))) && (!(((state == State.Locked)))) && (!(((state == State.Release))))));  // Consulta 31
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
