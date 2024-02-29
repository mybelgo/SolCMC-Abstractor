contract AssetTransfer {
	enum StateType {Active, OfferPlaced, PendingInspection, Inspected, Appraised, NotionalAcceptance, BuyerAccepted, SellerAccepted, Accepted, Terminated}
	address public InstanceOwner;
	string public Description;
	uint public AskingPrice;
	StateType public State;
	
	address public InstanceBuyer;
	uint public OfferPrice;
	address public InstanceInspector;
	address public InstanceAppraiser;
	
	
	function _constructor_(string memory description, uint256 price) el_constructor public {
		InstanceOwner = msg.sender;
		AskingPrice = price;
		Description = description;
		State = StateType.Active;
	}
	
	
	function Terminate() public {
		require(State != StateType.Terminated &&
		        State != StateType.Accepted &&
		        State != StateType.SellerAccepted);
		
		if (msg.sender != InstanceOwner) { revert(); }
		
		State = StateType.Terminated;
	}
	
	
	function Modify(string memory description, uint256 price) public {
		require(State == StateType.Active);
		
		if (InstanceOwner != msg.sender) { revert(); }
		
		Description = description;
		AskingPrice = price;
	}
	
	
	function MakeOffer(address inspector, address appraiser, uint256 offerPrice) public {
		require(State == StateType.Active);
		
		if (msg.sender == InstanceOwner) { revert(); }
		if (inspector == 0x0000000000000000000000000000000000000000 ||
			appraiser == 0x0000000000000000000000000000000000000000 ||
			offerPrice == 0) { revert(); }
		
		InstanceBuyer = msg.sender;
		InstanceInspector = inspector;
		InstanceAppraiser = appraiser;
		OfferPrice = offerPrice;
		State = StateType.OfferPlaced;
	}
	
	
	function AcceptOffer() public {
		require(State == StateType.OfferPlaced);
		
		if (msg.sender != InstanceOwner) { revert(); }
		
		State = StateType.PendingInspection;
	}
	
	
	function Reject() public {
		require(State == StateType.OfferPlaced ||
		        State == StateType.PendingInspection ||
		        State == StateType.Inspected ||
		        State == StateType.Appraised ||
		        State == StateType.NotionalAcceptance ||
		        State == StateType.BuyerAccepted);
		
		if (msg.sender != InstanceOwner) { revert(); }
		
		InstanceBuyer = 0x0000000000000000000000000000000000000000;
		State = StateType.Active;
	}
	
	
	function Accept() public {
		require(State == StateType.NotionalAcceptance ||
		        State == StateType.BuyerAccepted ||
		        State == StateType.SellerAccepted);
		
		if (msg.sender == InstanceBuyer) {
			if (State == StateType.NotionalAcceptance) {
				State = StateType.BuyerAccepted;
			} else if (State == StateType.SellerAccepted) {
				State = StateType.Accepted;
			} else { revert(); }
		} else if (msg.sender == InstanceOwner){
			if (State == StateType.NotionalAcceptance) {
				State = StateType.SellerAccepted;
			} else if (State == StateType.BuyerAccepted) {
				State = StateType.Accepted;
			} else { revert(); }
		} else { revert(); }
	}
	
	
	function ModifyOffer(uint256 offerPrice) public {
		require (State == StateType.OfferPlaced);
		
		if (msg.sender != InstanceBuyer || offerPrice == 0) { revert(); }
		if (offerPrice == 0) { revert(); }
		
		OfferPrice = offerPrice;
	}
	
	
	function RescindOffer() public {
		require(State == StateType.OfferPlaced ||
		       State == StateType.PendingInspection ||
		       State == StateType.Inspected ||
		       State == StateType.Appraised ||
		       State == StateType.NotionalAcceptance ||
		       State == StateType.SellerAccepted);
		
		if (msg.sender != InstanceBuyer) { revert(); }
		
		InstanceBuyer = 0x0000000000000000000000000000000000000000;
		OfferPrice = 0;
		State = StateType.Active;
	}
	
	
	function MarkAppraised() public {
		require(State == StateType.PendingInspection || State == StateType.Inspected);
		
		if (msg.sender != InstanceAppraiser) { revert(); }
		
		if (State == StateType.PendingInspection) {
			State = StateType.Appraised;
		} else if (State == StateType.Inspected) {
			State = StateType.NotionalAcceptance;
		}
	}
	
	
	function MarkInspected() public {
		require(State == StateType.PendingInspection || State == StateType.Appraised);
		
		if (msg.sender != InstanceInspector) { revert(); }
		
		if (State == StateType.PendingInspection) {
			State = StateType.Inspected;
		} else if (State == StateType.Appraised) {
			State = StateType.NotionalAcceptance;
		}
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (Terminate habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)));  // Consulta 0
	}

	function consulta_1(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (Modify habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.Active)));  // Consulta 1
	}

	function consulta_2(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (MakeOffer habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.Active)));  // Consulta 2
	}

	function consulta_3(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (AcceptOffer habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.OfferPlaced)));  // Consulta 3
	}

	function consulta_4(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (Reject habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted)));  // Consulta 4
	}

	function consulta_5(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (Accept habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted)));  // Consulta 5
	}

	function consulta_6(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (ModifyOffer habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.OfferPlaced)));  // Consulta 6
	}

	function consulta_7(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (RescindOffer habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted)));  // Consulta 7
	}

	function consulta_8(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (MarkAppraised habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.PendingInspection || State == StateType.Inspected)));  // Consulta 8
	}

	function consulta_9(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Terminate-Modify-MakeOffer) ---MakeOffer--> (MarkInspected habilitada)
		require(((State != StateType.Terminated && 		        State != StateType.Accepted && 		        State != StateType.SellerAccepted)) && ((State == StateType.Active)) && ((State == StateType.Active)) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		        State == StateType.PendingInspection || 		        State == StateType.Inspected || 		        State == StateType.Appraised || 		        State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted))) && (!((State == StateType.NotionalAcceptance || 		        State == StateType.BuyerAccepted || 		        State == StateType.SellerAccepted))) && (!((State == StateType.OfferPlaced))) && (!((State == StateType.OfferPlaced || 		       State == StateType.PendingInspection || 		       State == StateType.Inspected || 		       State == StateType.Appraised || 		       State == StateType.NotionalAcceptance || 		       State == StateType.SellerAccepted))) && (!((State == StateType.PendingInspection || State == StateType.Inspected))) && (!((State == StateType.PendingInspection || State == StateType.Appraised))));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((State == StateType.PendingInspection || State == StateType.Appraised)));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
