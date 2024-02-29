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

	function consulta_0(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (MakeOffer-Reject-AcceptOffer)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced))));  // Consulta 0
	}

	function consulta_1(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (Reject-AcceptOffer)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.OfferPlaced)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable)))));  // Consulta 1
	}

	function consulta_2(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (MakeOffer-AcceptOffer)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.OfferPlaced)))));  // Consulta 2
	}

	function consulta_3(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (MakeOffer-Reject)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.ItemAvailable)) && ((State == StateType.OfferPlaced)) && (!((State == StateType.OfferPlaced)))));  // Consulta 3
	}

	function consulta_4(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (AcceptOffer)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 4
	}

	function consulta_5(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (Reject)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.OfferPlaced)) && (!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced)))));  // Consulta 5
	}

	function consulta_6(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> (MakeOffer)
		require(!construido);
		_constructor_(description, price);
		assert(!(((State == StateType.ItemAvailable)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced)))));  // Consulta 6
	}

	function consulta_7(string memory description, int price) consulta public {
		// (inicio) ---_constructor_--> ()
		require(!construido);
		_constructor_(description, price);
		assert(!((!((State == StateType.ItemAvailable))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced)))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
