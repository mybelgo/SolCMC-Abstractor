

contract AssetTransfer {
    enum StateType { Active, OfferPlaced, PendingInspection, Inspected, Appraised, NotionalAcceptance, BuyerAccepted, SellerAccepted, Accepted, Terminated }
    address InstanceOwner;
    uint AskingPrice;
    StateType State;

    address InstanceBuyer;
    uint OfferPrice;
    address InstanceInspector;
    address InstanceAppraiser;

    function _constructor_(uint256 price) el_constructor public
    {
        InstanceOwner = msg.sender;
        AskingPrice = price;
        State = StateType.Active;
    }

    function Terminate() public
    {
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        // FIX: Add this precondition
        if (State == StateType.Terminated || State == StateType.Accepted || State == StateType.SellerAccepted)
        {
                    revert();
        }

        State = StateType.Terminated;
    }

    function Modify(uint256 price) public
    {

        if (State != StateType.Active)
        {
            revert();
        }
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        AskingPrice = price;
    }

    function MakeOffer(address inspector, address appraiser, uint256 offerPrice) public
    {

        if (inspector == address(0x0) || appraiser == address(0x0) || offerPrice == 0)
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

    function AcceptOffer() public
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

    function Reject() public
    {

        if (State != StateType.OfferPlaced && State != StateType.PendingInspection && State != StateType.Inspected && State != StateType.Appraised && State != StateType.NotionalAcceptance && State != StateType.BuyerAccepted)
        {
            revert();
        }
        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        InstanceBuyer = address(0x0);
        State = StateType.Active;
    }

    function Accept() public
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

    function ModifyOffer(uint256 offerPrice) public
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

    function RescindOffer() public
    {

        if (State != StateType.OfferPlaced && State != StateType.PendingInspection && State != StateType.Inspected && State != StateType.Appraised && State != StateType.NotionalAcceptance && State != StateType.SellerAccepted)
        {
            revert();
        }
        if (InstanceBuyer != msg.sender)
        {
            revert();
        }

        InstanceBuyer = address(0x0);
        OfferPrice = 0;
        State = StateType.Active;
    }

    function MarkAppraised() public
    {

        if (InstanceAppraiser != msg.sender)
        {
            revert();
        }

        if (State != StateType.PendingInspection && State != StateType.Inspected)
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
    }

    function MarkInspected() public
    {

        if (InstanceInspector != msg.sender)
        {
            revert();
        }

        if (State != StateType.PendingInspection && State != StateType.Appraised)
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
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---Terminate--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		Terminate();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 0
	}

	function consulta_1(uint256 price) consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---Modify--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		Modify(price);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 1
	}

	function consulta_2(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---MakeOffer--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---AcceptOffer--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		AcceptOffer();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---Reject--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		Reject();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---Accept--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		Accept();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 5
	}

	function consulta_6(uint256 offerPrice) consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---ModifyOffer--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		ModifyOffer(offerPrice);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---RescindOffer--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		RescindOffer();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---MarkAppraised--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		MarkAppraised();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate()) ---MarkInspected--> (Accept()-AcceptOffer()-MakeOffer(inspector, appraiser, offerPrice)-MarkAppraised()-MarkInspected()-Modify(price)-ModifyOffer(offerPrice)-Reject()-RescindOffer()-Terminate())
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		MarkInspected();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
