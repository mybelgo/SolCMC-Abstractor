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

	function consulta_0(int offerPrice) consulta public {
		// (MakeOffer) ---MakeOffer--> (MakeOffer habilitada)
		require(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!((State == StateType.ItemAvailable)));  // Consulta 0
	}

	function consulta_1(int offerPrice) consulta public {
		// (MakeOffer) ---MakeOffer--> (Reject habilitada)
		require(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!((State == StateType.OfferPlaced)));  // Consulta 1
	}

	function consulta_2(int offerPrice) consulta public {
		// (MakeOffer) ---MakeOffer--> (AcceptOffer habilitada)
		require(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced))));
		MakeOffer(offerPrice);
		assert(!((State == StateType.OfferPlaced)));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
