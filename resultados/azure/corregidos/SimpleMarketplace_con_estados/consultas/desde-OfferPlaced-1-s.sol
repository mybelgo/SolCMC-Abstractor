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
		// (OfferPlaced) ---Reject--> (ItemAvailable)
		require(State == StateType.OfferPlaced);
		Reject();
		assert(!(State == StateType.ItemAvailable));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (OfferPlaced) ---Reject--> (OfferPlaced)
		require(State == StateType.OfferPlaced);
		Reject();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (OfferPlaced) ---Reject--> (Accepted)
		require(State == StateType.OfferPlaced);
		Reject();
		assert(!(State == StateType.Accepted));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (OfferPlaced) ---AcceptOffer--> (ItemAvailable)
		require(State == StateType.OfferPlaced);
		AcceptOffer();
		assert(!(State == StateType.ItemAvailable));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (OfferPlaced) ---AcceptOffer--> (OfferPlaced)
		require(State == StateType.OfferPlaced);
		AcceptOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (OfferPlaced) ---AcceptOffer--> (Accepted)
		require(State == StateType.OfferPlaced);
		AcceptOffer();
		assert(!(State == StateType.Accepted));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
