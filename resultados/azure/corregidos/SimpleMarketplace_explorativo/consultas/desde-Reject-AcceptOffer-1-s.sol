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
		require(State == StateType.OfferPlaced);
		
		if ( msg.sender != InstanceOwner ) { revert(); }
		
		State = StateType.Accepted;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (MakeOffer-Reject-AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (Reject-AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (MakeOffer-AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.OfferPlaced)))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (MakeOffer-Reject)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.OfferPlaced)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (Reject)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Reject-AcceptOffer) ---Reject--> (MakeOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced)))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Reject-AcceptOffer) ---Reject--> ()
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		Reject();
		assert(!((!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced)))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (MakeOffer-Reject-AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (Reject-AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable)))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (MakeOffer-AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.OfferPlaced)))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (MakeOffer-Reject)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.OfferPlaced)))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (AcceptOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (Reject)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> (MakeOffer)
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced)))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (Reject-AcceptOffer) ---AcceptOffer--> ()
		require(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))));
		AcceptOffer();
		assert(!((!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced)))));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
