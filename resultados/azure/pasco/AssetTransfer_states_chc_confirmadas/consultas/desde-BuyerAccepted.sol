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

    function Terminate() fue_construido  public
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

    function Modify(uint256 price) fue_construido  public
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

    function MakeOffer(address inspector, address appraiser, uint256 offerPrice) fue_construido  public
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

        InstanceBuyer = address(0x0);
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

        InstanceBuyer = address(0x0);
        OfferPrice = 0;
        State = StateType.Active;
    }

    function MarkAppraised() fue_construido  public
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

    function MarkInspected() fue_construido  public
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
		// (BuyerAccepted) ---Terminate--> (Active)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.Active));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (BuyerAccepted) ---Terminate--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (BuyerAccepted) ---Terminate--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.PendingInspection));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (BuyerAccepted) ---Terminate--> (Inspected)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.Inspected));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (BuyerAccepted) ---Terminate--> (Appraised)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.Appraised));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (BuyerAccepted) ---Terminate--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (BuyerAccepted) ---Terminate--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (BuyerAccepted) ---Terminate--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.SellerAccepted));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (BuyerAccepted) ---Terminate--> (Accepted)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.Accepted));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (BuyerAccepted) ---Terminate--> (Terminated)
		require(State == StateType.BuyerAccepted);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 9
	}

	function consulta_10(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (Active)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.Active));  // Consulta 10
	}

	function consulta_11(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.OfferPlaced));  // Consulta 11
	}

	function consulta_12(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.PendingInspection));  // Consulta 12
	}

	function consulta_13(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (Inspected)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.Inspected));  // Consulta 13
	}

	function consulta_14(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (Appraised)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.Appraised));  // Consulta 14
	}

	function consulta_15(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 15
	}

	function consulta_16(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 16
	}

	function consulta_17(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.SellerAccepted));  // Consulta 17
	}

	function consulta_18(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (Accepted)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.Accepted));  // Consulta 18
	}

	function consulta_19(uint256 price) consulta public {
		// (BuyerAccepted) ---Modify--> (Terminated)
		require(State == StateType.BuyerAccepted);
		Modify(price);
		assert(!(State == StateType.Terminated));  // Consulta 19
	}

	function consulta_20(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (Active)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Active));  // Consulta 20
	}

	function consulta_21(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.OfferPlaced));  // Consulta 21
	}

	function consulta_22(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.PendingInspection));  // Consulta 22
	}

	function consulta_23(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (Inspected)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Inspected));  // Consulta 23
	}

	function consulta_24(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (Appraised)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Appraised));  // Consulta 24
	}

	function consulta_25(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 25
	}

	function consulta_26(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 26
	}

	function consulta_27(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.SellerAccepted));  // Consulta 27
	}

	function consulta_28(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (Accepted)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Accepted));  // Consulta 28
	}

	function consulta_29(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---MakeOffer--> (Terminated)
		require(State == StateType.BuyerAccepted);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Terminated));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (Active)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.Active));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.PendingInspection));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (Inspected)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.Inspected));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (Appraised)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.Appraised));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.SellerAccepted));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (Accepted)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.Accepted));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (BuyerAccepted) ---AcceptOffer--> (Terminated)
		require(State == StateType.BuyerAccepted);
		AcceptOffer();
		assert(!(State == StateType.Terminated));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (BuyerAccepted) ---Reject--> (Active)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.Active));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (BuyerAccepted) ---Reject--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.OfferPlaced));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (BuyerAccepted) ---Reject--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.PendingInspection));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (BuyerAccepted) ---Reject--> (Inspected)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.Inspected));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (BuyerAccepted) ---Reject--> (Appraised)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.Appraised));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (BuyerAccepted) ---Reject--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (BuyerAccepted) ---Reject--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (BuyerAccepted) ---Reject--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.SellerAccepted));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (BuyerAccepted) ---Reject--> (Accepted)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.Accepted));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (BuyerAccepted) ---Reject--> (Terminated)
		require(State == StateType.BuyerAccepted);
		Reject();
		assert(!(State == StateType.Terminated));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (BuyerAccepted) ---Accept--> (Active)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.Active));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (BuyerAccepted) ---Accept--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.OfferPlaced));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (BuyerAccepted) ---Accept--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.PendingInspection));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (BuyerAccepted) ---Accept--> (Inspected)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.Inspected));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (BuyerAccepted) ---Accept--> (Appraised)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.Appraised));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (BuyerAccepted) ---Accept--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (BuyerAccepted) ---Accept--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (BuyerAccepted) ---Accept--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.SellerAccepted));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (BuyerAccepted) ---Accept--> (Accepted)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.Accepted));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (BuyerAccepted) ---Accept--> (Terminated)
		require(State == StateType.BuyerAccepted);
		Accept();
		assert(!(State == StateType.Terminated));  // Consulta 59
	}

	function consulta_60(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (Active)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Active));  // Consulta 60
	}

	function consulta_61(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.OfferPlaced));  // Consulta 61
	}

	function consulta_62(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.PendingInspection));  // Consulta 62
	}

	function consulta_63(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (Inspected)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Inspected));  // Consulta 63
	}

	function consulta_64(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (Appraised)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Appraised));  // Consulta 64
	}

	function consulta_65(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 65
	}

	function consulta_66(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 66
	}

	function consulta_67(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.SellerAccepted));  // Consulta 67
	}

	function consulta_68(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (Accepted)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Accepted));  // Consulta 68
	}

	function consulta_69(uint256 offerPrice) consulta public {
		// (BuyerAccepted) ---ModifyOffer--> (Terminated)
		require(State == StateType.BuyerAccepted);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Terminated));  // Consulta 69
	}

	function consulta_70() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (Active)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.Active));  // Consulta 70
	}

	function consulta_71() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 71
	}

	function consulta_72() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.PendingInspection));  // Consulta 72
	}

	function consulta_73() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (Inspected)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.Inspected));  // Consulta 73
	}

	function consulta_74() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (Appraised)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.Appraised));  // Consulta 74
	}

	function consulta_75() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 75
	}

	function consulta_76() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.SellerAccepted));  // Consulta 77
	}

	function consulta_78() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (Accepted)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.Accepted));  // Consulta 78
	}

	function consulta_79() consulta public {
		// (BuyerAccepted) ---RescindOffer--> (Terminated)
		require(State == StateType.BuyerAccepted);
		RescindOffer();
		assert(!(State == StateType.Terminated));  // Consulta 79
	}

	function consulta_80() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (Active)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.Active));  // Consulta 80
	}

	function consulta_81() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.OfferPlaced));  // Consulta 81
	}

	function consulta_82() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.PendingInspection));  // Consulta 82
	}

	function consulta_83() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (Inspected)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.Inspected));  // Consulta 83
	}

	function consulta_84() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (Appraised)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.Appraised));  // Consulta 84
	}

	function consulta_85() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 85
	}

	function consulta_86() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 86
	}

	function consulta_87() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.SellerAccepted));  // Consulta 87
	}

	function consulta_88() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (Accepted)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.Accepted));  // Consulta 88
	}

	function consulta_89() consulta public {
		// (BuyerAccepted) ---MarkAppraised--> (Terminated)
		require(State == StateType.BuyerAccepted);
		MarkAppraised();
		assert(!(State == StateType.Terminated));  // Consulta 89
	}

	function consulta_90() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (Active)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.Active));  // Consulta 90
	}

	function consulta_91() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (OfferPlaced)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.OfferPlaced));  // Consulta 91
	}

	function consulta_92() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (PendingInspection)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.PendingInspection));  // Consulta 92
	}

	function consulta_93() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (Inspected)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.Inspected));  // Consulta 93
	}

	function consulta_94() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (Appraised)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.Appraised));  // Consulta 94
	}

	function consulta_95() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (NotionalAcceptance)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 95
	}

	function consulta_96() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (BuyerAccepted)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 96
	}

	function consulta_97() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (SellerAccepted)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.SellerAccepted));  // Consulta 97
	}

	function consulta_98() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (Accepted)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.Accepted));  // Consulta 98
	}

	function consulta_99() consulta public {
		// (BuyerAccepted) ---MarkInspected--> (Terminated)
		require(State == StateType.BuyerAccepted);
		MarkInspected();
		assert(!(State == StateType.Terminated));  // Consulta 99
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
