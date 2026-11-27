pragma solidity 0.8.23;

contract AssetTransfer
{
    enum StateType { Active, OfferPlaced, PendingInspection, Inspected, Appraised, NotionalAcceptance, BuyerAccepted, SellerAccepted, Accepted, Terminated }
    address public InstanceOwner;
    string public Description;
    uint public AskingPrice;
    StateType public State;

    address public InstanceBuyer;
    uint public OfferPrice;
    address public InstanceInspector;
    address public InstanceAppraiser;

    function _constructor_(string memory description, uint256 price) el_constructor public
    {
        InstanceOwner = msg.sender;
        AskingPrice = price;
        Description = description;
        State = StateType.Active;
    }

    function Terminate() fue_construido  public
    {
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        State = StateType.Terminated;
    }

    function Modify(string memory description, uint256 price) fue_construido  public
    {
        if (State != StateType.Active)
        {
            revert();
        }
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        Description = description;
        AskingPrice = price;
    }

    function MakeOffer(address inspector, address appraiser, uint256 offerPrice) fue_construido  public
    {
        if (inspector == 0x0000000000000000000000000000000000000000 || appraiser == 0x0000000000000000000000000000000000000000 || offerPrice == 0)
        {
            revert();
        }
        if (State != StateType.Active)
        {
            revert();
        }
        // Cannot enforce "AllowedRoles":["Buyer"] because Role information is unavailable
        if (InstanceOwner == msg.sender) // not expressible in the current specification language
        {
            revert();
        }

        InstanceBuyer = msg.sender;
        InstanceInspector = inspector;
        InstanceAppraiser = appraiser;
        OfferPrice = offerPrice;
        State = StateType.OfferPlaced;
    }

    function AcceptOffer() fue_construido  public
    {
        if (State != StateType.OfferPlaced)
        {
            revert();
        }
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        State = StateType.PendingInspection;
    }

    function Reject() fue_construido  public
    {
        if (State != StateType.OfferPlaced && State != StateType.PendingInspection && State != StateType.Inspected && State != StateType.Appraised && State != StateType.NotionalAcceptance && State != StateType.BuyerAccepted)
        {
            revert();
        }
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        InstanceBuyer = 0x0000000000000000000000000000000000000000;
        State = StateType.Active;
    }

    function Accept() fue_construido  public
    {
        if (msg.sender != InstanceBuyer && msg.sender != InstanceOwner)
        {
            revert();
        }

        if (msg.sender == InstanceOwner &&
            State != StateType.NotionalAcceptance &&
            State != StateType.BuyerAccepted)
        {
            revert();
        }

        if (msg.sender == InstanceBuyer &&
            State != StateType.NotionalAcceptance &&
            State != StateType.SellerAccepted)
        {
            revert();
        }

        if (msg.sender == InstanceBuyer)
        {
            if (State == StateType.NotionalAcceptance)
            {
                State = StateType.BuyerAccepted;
            }
            else if (State == StateType.SellerAccepted)
            {
                State = StateType.Accepted;
            }
        }
        else
        {
            if (State == StateType.NotionalAcceptance)
            {
                State = StateType.SellerAccepted;
            }
            else if (State == StateType.BuyerAccepted)
            {
                State = StateType.Accepted;
            }
        }
    }

    function ModifyOffer(uint256 offerPrice) fue_construido  public
    {
        if (State != StateType.OfferPlaced)
        {
            revert();
        }
        if (InstanceBuyer != msg.sender || offerPrice == 0)
        {
            revert();
        }

        OfferPrice = offerPrice;
    }

    function RescindOffer() fue_construido  public
    {
        if (State != StateType.OfferPlaced && State != StateType.PendingInspection && State != StateType.Inspected && State != StateType.Appraised && State != StateType.NotionalAcceptance && State != StateType.SellerAccepted)
        {
            revert();
        }
        if (InstanceBuyer != msg.sender)
        {
            revert();
        }

        InstanceBuyer = 0x0000000000000000000000000000000000000000;
        OfferPrice = 0;
        State = StateType.Active;
    }

    function MarkAppraised() fue_construido  public
    {
        if (InstanceAppraiser != msg.sender)
        {
            revert();
        }

        if (State == StateType.PendingInspection)
        {
            State = StateType.Appraised;
        }
        else if (State == StateType.Inspected)
        {
            State = StateType.NotionalAcceptance;
        }
        else
        {
            revert();
        }
    }

    function MarkInspected() fue_construido  public
    {
        if (InstanceInspector != msg.sender)
        {
            revert();
        }

        if (State == StateType.PendingInspection)
        {
            State = StateType.Inspected;
        }
        else if (State == StateType.Appraised)
        {
            State = StateType.NotionalAcceptance;
        }
        else
        {
            revert();
        }
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete InstanceOwner; delete Description; delete AskingPrice; delete State; delete InstanceBuyer; delete OfferPrice; delete InstanceInspector; delete InstanceAppraiser; _; }

	function consulta_0(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (Terminate habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))));  // Consulta 0
	}

	function consulta_1(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (Modify habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.Active))));  // Consulta 1
	}

	function consulta_2(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (MakeOffer habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.Active))));  // Consulta 2
	}

	function consulta_3(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (AcceptOffer habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.OfferPlaced))));  // Consulta 3
	}

	function consulta_4(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (Reject habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))));  // Consulta 4
	}

	function consulta_5(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (Accept habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted))));  // Consulta 5
	}

	function consulta_6(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (ModifyOffer habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.OfferPlaced))));  // Consulta 6
	}

	function consulta_7(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (RescindOffer habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))));  // Consulta 7
	}

	function consulta_8(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (MarkAppraised habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.PendingInspection || State == StateType.Inspected))));  // Consulta 8
	}

	function consulta_9(uint256 offerPrice) consulta public {
		// (AcceptOffer()-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (MarkInspected habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted))) && (((State == StateType.OfferPlaced || State == StateType.PendingInspection || State == StateType.Inspected || State == StateType.Appraised || State == StateType.NotionalAcceptance || State == StateType.SellerAccepted))) && (((State != StateType.Terminated && State != StateType.Accepted && State != StateType.SellerAccepted))) && (!(((State == StateType.NotionalAcceptance || State == StateType.BuyerAccepted || State == StateType.SellerAccepted)))) && (!(((State == StateType.Active)))) && (!(((State == StateType.PendingInspection || State == StateType.Inspected)))) && (!(((State == StateType.PendingInspection || State == StateType.Appraised)))) && (!(((State == StateType.Active)))));
		ModifyOffer(offerPrice);
		assert(!(((State == StateType.PendingInspection || State == StateType.Appraised))));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
