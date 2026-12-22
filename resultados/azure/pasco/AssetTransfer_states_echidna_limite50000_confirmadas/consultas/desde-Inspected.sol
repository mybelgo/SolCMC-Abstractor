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
		// (Inspected) ---Terminate--> (Active)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.Active));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Inspected) ---Terminate--> (OfferPlaced)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (Inspected) ---Terminate--> (PendingInspection)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.PendingInspection));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Inspected) ---Terminate--> (Inspected)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.Inspected));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Inspected) ---Terminate--> (Appraised)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.Appraised));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Inspected) ---Terminate--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Inspected) ---Terminate--> (BuyerAccepted)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Inspected) ---Terminate--> (SellerAccepted)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.SellerAccepted));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Inspected) ---Terminate--> (Accepted)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.Accepted));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Inspected) ---Terminate--> (Terminated)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Inspected) ---Terminate--> (complemento)
		require(State == StateType.Inspected);
		Terminate();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 10
	}

	function consulta_11(uint256 price) consulta public {
		// (Inspected) ---Modify--> (Active)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.Active));  // Consulta 11
	}

	function consulta_12(uint256 price) consulta public {
		// (Inspected) ---Modify--> (OfferPlaced)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.OfferPlaced));  // Consulta 12
	}

	function consulta_13(uint256 price) consulta public {
		// (Inspected) ---Modify--> (PendingInspection)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.PendingInspection));  // Consulta 13
	}

	function consulta_14(uint256 price) consulta public {
		// (Inspected) ---Modify--> (Inspected)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.Inspected));  // Consulta 14
	}

	function consulta_15(uint256 price) consulta public {
		// (Inspected) ---Modify--> (Appraised)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.Appraised));  // Consulta 15
	}

	function consulta_16(uint256 price) consulta public {
		// (Inspected) ---Modify--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 16
	}

	function consulta_17(uint256 price) consulta public {
		// (Inspected) ---Modify--> (BuyerAccepted)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 17
	}

	function consulta_18(uint256 price) consulta public {
		// (Inspected) ---Modify--> (SellerAccepted)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.SellerAccepted));  // Consulta 18
	}

	function consulta_19(uint256 price) consulta public {
		// (Inspected) ---Modify--> (Accepted)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.Accepted));  // Consulta 19
	}

	function consulta_20(uint256 price) consulta public {
		// (Inspected) ---Modify--> (Terminated)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(State == StateType.Terminated));  // Consulta 20
	}

	function consulta_21(uint256 price) consulta public {
		// (Inspected) ---Modify--> (complemento)
		require(State == StateType.Inspected);
		Modify(price);
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 21
	}

	function consulta_22(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (Active)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Active));  // Consulta 22
	}

	function consulta_23(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (OfferPlaced)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.OfferPlaced));  // Consulta 23
	}

	function consulta_24(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (PendingInspection)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.PendingInspection));  // Consulta 24
	}

	function consulta_25(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (Inspected)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Inspected));  // Consulta 25
	}

	function consulta_26(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (Appraised)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Appraised));  // Consulta 26
	}

	function consulta_27(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 27
	}

	function consulta_28(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (BuyerAccepted)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 28
	}

	function consulta_29(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (SellerAccepted)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.SellerAccepted));  // Consulta 29
	}

	function consulta_30(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (Accepted)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Accepted));  // Consulta 30
	}

	function consulta_31(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (Terminated)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Terminated));  // Consulta 31
	}

	function consulta_32(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Inspected) ---MakeOffer--> (complemento)
		require(State == StateType.Inspected);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (Inspected) ---AcceptOffer--> (Active)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.Active));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (Inspected) ---AcceptOffer--> (OfferPlaced)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (Inspected) ---AcceptOffer--> (PendingInspection)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.PendingInspection));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (Inspected) ---AcceptOffer--> (Inspected)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.Inspected));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (Inspected) ---AcceptOffer--> (Appraised)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.Appraised));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (Inspected) ---AcceptOffer--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (Inspected) ---AcceptOffer--> (BuyerAccepted)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (Inspected) ---AcceptOffer--> (SellerAccepted)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.SellerAccepted));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (Inspected) ---AcceptOffer--> (Accepted)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.Accepted));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (Inspected) ---AcceptOffer--> (Terminated)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(State == StateType.Terminated));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (Inspected) ---AcceptOffer--> (complemento)
		require(State == StateType.Inspected);
		AcceptOffer();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (Inspected) ---Reject--> (Active)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.Active));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (Inspected) ---Reject--> (OfferPlaced)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.OfferPlaced));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (Inspected) ---Reject--> (PendingInspection)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.PendingInspection));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (Inspected) ---Reject--> (Inspected)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.Inspected));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (Inspected) ---Reject--> (Appraised)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.Appraised));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (Inspected) ---Reject--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (Inspected) ---Reject--> (BuyerAccepted)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (Inspected) ---Reject--> (SellerAccepted)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.SellerAccepted));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (Inspected) ---Reject--> (Accepted)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.Accepted));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (Inspected) ---Reject--> (Terminated)
		require(State == StateType.Inspected);
		Reject();
		assert(!(State == StateType.Terminated));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (Inspected) ---Reject--> (complemento)
		require(State == StateType.Inspected);
		Reject();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (Inspected) ---Accept--> (Active)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.Active));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (Inspected) ---Accept--> (OfferPlaced)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.OfferPlaced));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (Inspected) ---Accept--> (PendingInspection)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.PendingInspection));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (Inspected) ---Accept--> (Inspected)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.Inspected));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (Inspected) ---Accept--> (Appraised)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.Appraised));  // Consulta 59
	}

	function consulta_60() consulta public {
		// (Inspected) ---Accept--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 60
	}

	function consulta_61() consulta public {
		// (Inspected) ---Accept--> (BuyerAccepted)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 61
	}

	function consulta_62() consulta public {
		// (Inspected) ---Accept--> (SellerAccepted)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.SellerAccepted));  // Consulta 62
	}

	function consulta_63() consulta public {
		// (Inspected) ---Accept--> (Accepted)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.Accepted));  // Consulta 63
	}

	function consulta_64() consulta public {
		// (Inspected) ---Accept--> (Terminated)
		require(State == StateType.Inspected);
		Accept();
		assert(!(State == StateType.Terminated));  // Consulta 64
	}

	function consulta_65() consulta public {
		// (Inspected) ---Accept--> (complemento)
		require(State == StateType.Inspected);
		Accept();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 65
	}

	function consulta_66(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (Active)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Active));  // Consulta 66
	}

	function consulta_67(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (OfferPlaced)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.OfferPlaced));  // Consulta 67
	}

	function consulta_68(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (PendingInspection)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.PendingInspection));  // Consulta 68
	}

	function consulta_69(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (Inspected)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Inspected));  // Consulta 69
	}

	function consulta_70(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (Appraised)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Appraised));  // Consulta 70
	}

	function consulta_71(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 71
	}

	function consulta_72(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (BuyerAccepted)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 72
	}

	function consulta_73(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (SellerAccepted)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.SellerAccepted));  // Consulta 73
	}

	function consulta_74(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (Accepted)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Accepted));  // Consulta 74
	}

	function consulta_75(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (Terminated)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(State == StateType.Terminated));  // Consulta 75
	}

	function consulta_76(uint256 offerPrice) consulta public {
		// (Inspected) ---ModifyOffer--> (complemento)
		require(State == StateType.Inspected);
		ModifyOffer(offerPrice);
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (Inspected) ---RescindOffer--> (Active)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.Active));  // Consulta 77
	}

	function consulta_78() consulta public {
		// (Inspected) ---RescindOffer--> (OfferPlaced)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 78
	}

	function consulta_79() consulta public {
		// (Inspected) ---RescindOffer--> (PendingInspection)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.PendingInspection));  // Consulta 79
	}

	function consulta_80() consulta public {
		// (Inspected) ---RescindOffer--> (Inspected)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.Inspected));  // Consulta 80
	}

	function consulta_81() consulta public {
		// (Inspected) ---RescindOffer--> (Appraised)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.Appraised));  // Consulta 81
	}

	function consulta_82() consulta public {
		// (Inspected) ---RescindOffer--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 82
	}

	function consulta_83() consulta public {
		// (Inspected) ---RescindOffer--> (BuyerAccepted)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 83
	}

	function consulta_84() consulta public {
		// (Inspected) ---RescindOffer--> (SellerAccepted)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.SellerAccepted));  // Consulta 84
	}

	function consulta_85() consulta public {
		// (Inspected) ---RescindOffer--> (Accepted)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.Accepted));  // Consulta 85
	}

	function consulta_86() consulta public {
		// (Inspected) ---RescindOffer--> (Terminated)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(State == StateType.Terminated));  // Consulta 86
	}

	function consulta_87() consulta public {
		// (Inspected) ---RescindOffer--> (complemento)
		require(State == StateType.Inspected);
		RescindOffer();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 87
	}

	function consulta_88() consulta public {
		// (Inspected) ---MarkAppraised--> (Active)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.Active));  // Consulta 88
	}

	function consulta_89() consulta public {
		// (Inspected) ---MarkAppraised--> (OfferPlaced)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.OfferPlaced));  // Consulta 89
	}

	function consulta_90() consulta public {
		// (Inspected) ---MarkAppraised--> (PendingInspection)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.PendingInspection));  // Consulta 90
	}

	function consulta_91() consulta public {
		// (Inspected) ---MarkAppraised--> (Inspected)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.Inspected));  // Consulta 91
	}

	function consulta_92() consulta public {
		// (Inspected) ---MarkAppraised--> (Appraised)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.Appraised));  // Consulta 92
	}

	function consulta_93() consulta public {
		// (Inspected) ---MarkAppraised--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 93
	}

	function consulta_94() consulta public {
		// (Inspected) ---MarkAppraised--> (BuyerAccepted)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 94
	}

	function consulta_95() consulta public {
		// (Inspected) ---MarkAppraised--> (SellerAccepted)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.SellerAccepted));  // Consulta 95
	}

	function consulta_96() consulta public {
		// (Inspected) ---MarkAppraised--> (Accepted)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.Accepted));  // Consulta 96
	}

	function consulta_97() consulta public {
		// (Inspected) ---MarkAppraised--> (Terminated)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(State == StateType.Terminated));  // Consulta 97
	}

	function consulta_98() consulta public {
		// (Inspected) ---MarkAppraised--> (complemento)
		require(State == StateType.Inspected);
		MarkAppraised();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 98
	}

	function consulta_99() consulta public {
		// (Inspected) ---MarkInspected--> (Active)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.Active));  // Consulta 99
	}

	function consulta_100() consulta public {
		// (Inspected) ---MarkInspected--> (OfferPlaced)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.OfferPlaced));  // Consulta 100
	}

	function consulta_101() consulta public {
		// (Inspected) ---MarkInspected--> (PendingInspection)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.PendingInspection));  // Consulta 101
	}

	function consulta_102() consulta public {
		// (Inspected) ---MarkInspected--> (Inspected)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.Inspected));  // Consulta 102
	}

	function consulta_103() consulta public {
		// (Inspected) ---MarkInspected--> (Appraised)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.Appraised));  // Consulta 103
	}

	function consulta_104() consulta public {
		// (Inspected) ---MarkInspected--> (NotionalAcceptance)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 104
	}

	function consulta_105() consulta public {
		// (Inspected) ---MarkInspected--> (BuyerAccepted)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 105
	}

	function consulta_106() consulta public {
		// (Inspected) ---MarkInspected--> (SellerAccepted)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.SellerAccepted));  // Consulta 106
	}

	function consulta_107() consulta public {
		// (Inspected) ---MarkInspected--> (Accepted)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.Accepted));  // Consulta 107
	}

	function consulta_108() consulta public {
		// (Inspected) ---MarkInspected--> (Terminated)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(State == StateType.Terminated));  // Consulta 108
	}

	function consulta_109() consulta public {
		// (Inspected) ---MarkInspected--> (complemento)
		require(State == StateType.Inspected);
		MarkInspected();
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 109
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
