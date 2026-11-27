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

	function consulta_0() consulta public {
		// (PendingInspection) ---Terminate--> (Active)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.Active));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (PendingInspection) ---Terminate--> (OfferPlaced)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (PendingInspection) ---Terminate--> (PendingInspection)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.PendingInspection));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (PendingInspection) ---Terminate--> (Inspected)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.Inspected));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (PendingInspection) ---Terminate--> (Appraised)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.Appraised));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (PendingInspection) ---Terminate--> (NotionalAcceptance)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (PendingInspection) ---Terminate--> (BuyerAccepted)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (PendingInspection) ---Terminate--> (SellerAccepted)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.SellerAccepted));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (PendingInspection) ---Terminate--> (Accepted)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.Accepted));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (PendingInspection) ---Terminate--> (Terminated)
		require(State == StateType.PendingInspection);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (PendingInspection) ---Reject--> (Active)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.Active));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (PendingInspection) ---Reject--> (OfferPlaced)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.OfferPlaced));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (PendingInspection) ---Reject--> (PendingInspection)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.PendingInspection));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (PendingInspection) ---Reject--> (Inspected)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.Inspected));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (PendingInspection) ---Reject--> (Appraised)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.Appraised));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (PendingInspection) ---Reject--> (NotionalAcceptance)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (PendingInspection) ---Reject--> (BuyerAccepted)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (PendingInspection) ---Reject--> (SellerAccepted)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.SellerAccepted));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (PendingInspection) ---Reject--> (Accepted)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.Accepted));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (PendingInspection) ---Reject--> (Terminated)
		require(State == StateType.PendingInspection);
		Reject();
		assert(!(State == StateType.Terminated));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (PendingInspection) ---RescindOffer--> (Active)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.Active));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (PendingInspection) ---RescindOffer--> (OfferPlaced)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (PendingInspection) ---RescindOffer--> (PendingInspection)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.PendingInspection));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (PendingInspection) ---RescindOffer--> (Inspected)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.Inspected));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (PendingInspection) ---RescindOffer--> (Appraised)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.Appraised));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (PendingInspection) ---RescindOffer--> (NotionalAcceptance)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (PendingInspection) ---RescindOffer--> (BuyerAccepted)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (PendingInspection) ---RescindOffer--> (SellerAccepted)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.SellerAccepted));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (PendingInspection) ---RescindOffer--> (Accepted)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.Accepted));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (PendingInspection) ---RescindOffer--> (Terminated)
		require(State == StateType.PendingInspection);
		RescindOffer();
		assert(!(State == StateType.Terminated));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (PendingInspection) ---MarkAppraised--> (Active)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.Active));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (PendingInspection) ---MarkAppraised--> (OfferPlaced)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.OfferPlaced));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (PendingInspection) ---MarkAppraised--> (PendingInspection)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.PendingInspection));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (PendingInspection) ---MarkAppraised--> (Inspected)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.Inspected));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (PendingInspection) ---MarkAppraised--> (Appraised)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.Appraised));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (PendingInspection) ---MarkAppraised--> (NotionalAcceptance)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (PendingInspection) ---MarkAppraised--> (BuyerAccepted)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (PendingInspection) ---MarkAppraised--> (SellerAccepted)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.SellerAccepted));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (PendingInspection) ---MarkAppraised--> (Accepted)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.Accepted));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (PendingInspection) ---MarkAppraised--> (Terminated)
		require(State == StateType.PendingInspection);
		MarkAppraised();
		assert(!(State == StateType.Terminated));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (PendingInspection) ---MarkInspected--> (Active)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.Active));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (PendingInspection) ---MarkInspected--> (OfferPlaced)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.OfferPlaced));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (PendingInspection) ---MarkInspected--> (PendingInspection)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.PendingInspection));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (PendingInspection) ---MarkInspected--> (Inspected)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.Inspected));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (PendingInspection) ---MarkInspected--> (Appraised)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.Appraised));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (PendingInspection) ---MarkInspected--> (NotionalAcceptance)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (PendingInspection) ---MarkInspected--> (BuyerAccepted)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (PendingInspection) ---MarkInspected--> (SellerAccepted)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.SellerAccepted));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (PendingInspection) ---MarkInspected--> (Accepted)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.Accepted));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (PendingInspection) ---MarkInspected--> (Terminated)
		require(State == StateType.PendingInspection);
		MarkInspected();
		assert(!(State == StateType.Terminated));  // Consulta 49
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
