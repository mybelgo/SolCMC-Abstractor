contract SimpleMarketplace {
	enum StateType {ItemAvailable, OfferPlaced, Accepted}
	StateType public State;
	
	address public InstanceOwner;
	address public InstanceBuyer;
	string public Description;
	int public AskingPrice;
	int public OfferPrice;
	
	
	function _constructor_(string memory description, int price) el_constructor public {
		InstanceOwner = msg.sender;
		Description = description;
		AskingPrice = price;
		State = StateType.ItemAvailable;
	}
	
	
	function MakeOffer(int offerPrice) public {
		require(State == StateType.ItemAvailable);
		
		if (InstanceOwner == msg.sender) { revert(); }
		if (offerPrice == 0) { revert(); }
		
		InstanceBuyer = msg.sender;
		OfferPrice = offerPrice;
		State = StateType.OfferPlaced;
	}
	
	
	function Reject() public {
		require(State == StateType.OfferPlaced);
		
		if (InstanceOwner != msg.sender) { revert(); }
		
		InstanceBuyer = 0x0000000000000000000000000000000000000000;
		State = StateType.ItemAvailable;
	}
	
	
	function AcceptOffer() public {
		if ( msg.sender != InstanceOwner ) { revert(); }
		
		State = StateType.Accepted;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (MakeOffer-Reject-AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (true || true)));  // Consulta 0
	}

	function consulta_1(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (Reject-AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!(((State == StateType.OfferPlaced)) && (true || true) && (!((State == StateType.ItemAvailable)))));  // Consulta 1
	}

	function consulta_2(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (MakeOffer-AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced)))));  // Consulta 2
	}

	function consulta_3(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (MakeOffer-Reject)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!(true || true))));  // Consulta 3
	}

	function consulta_4(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!((true || true) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 4
	}

	function consulta_5(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (Reject)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!(true || true))));  // Consulta 5
	}

	function consulta_6(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> (MakeOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!(true || true))));  // Consulta 6
	}

	function consulta_7(int offerPrice) consulta public {
		// (MakeOffer-AcceptOffer) ---MakeOffer--> ()
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!((!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced))) && (!(true || true))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (MakeOffer-Reject-AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (true || true)));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (Reject-AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced)) && (true || true) && (!((State == StateType.ItemAvailable)))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (MakeOffer-AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced)))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (MakeOffer-Reject)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!(true || true))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (AcceptOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!((true || true) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (Reject)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!(true || true))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> (MakeOffer)
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!(true || true))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (MakeOffer-AcceptOffer) ---AcceptOffer--> ()
		require(((State == StateType.ItemAvailable)) && (true || true) && (!((State == StateType.OfferPlaced))));
		AcceptOffer();
		assert(!((!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced))) && (!(true || true))));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
