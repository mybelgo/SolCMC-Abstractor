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
		// (Active) ---Terminate--> (Active)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.Active));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Active) ---Terminate--> (OfferPlaced)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (Active) ---Terminate--> (PendingInspection)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.PendingInspection));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Active) ---Terminate--> (Inspected)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.Inspected));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Active) ---Terminate--> (Appraised)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.Appraised));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Active) ---Terminate--> (NotionalAcceptance)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Active) ---Terminate--> (BuyerAccepted)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Active) ---Terminate--> (SellerAccepted)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.SellerAccepted));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Active) ---Terminate--> (Accepted)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.Accepted));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Active) ---Terminate--> (Terminated)
		require(State == StateType.Active);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 9
	}

	function consulta_10(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (Active)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.Active));  // Consulta 10
	}

	function consulta_11(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (OfferPlaced)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.OfferPlaced));  // Consulta 11
	}

	function consulta_12(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (PendingInspection)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.PendingInspection));  // Consulta 12
	}

	function consulta_13(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (Inspected)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.Inspected));  // Consulta 13
	}

	function consulta_14(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (Appraised)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.Appraised));  // Consulta 14
	}

	function consulta_15(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (NotionalAcceptance)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 15
	}

	function consulta_16(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (BuyerAccepted)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 16
	}

	function consulta_17(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (SellerAccepted)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.SellerAccepted));  // Consulta 17
	}

	function consulta_18(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (Accepted)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.Accepted));  // Consulta 18
	}

	function consulta_19(string memory description, uint256 price) consulta public {
		// (Active) ---Modify--> (Terminated)
		require(State == StateType.Active);
		Modify(description, price);
		assert(!(State == StateType.Terminated));  // Consulta 19
	}

	function consulta_20(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (Active)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Active));  // Consulta 20
	}

	function consulta_21(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (OfferPlaced)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.OfferPlaced));  // Consulta 21
	}

	function consulta_22(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (PendingInspection)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.PendingInspection));  // Consulta 22
	}

	function consulta_23(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (Inspected)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Inspected));  // Consulta 23
	}

	function consulta_24(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (Appraised)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Appraised));  // Consulta 24
	}

	function consulta_25(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (NotionalAcceptance)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 25
	}

	function consulta_26(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (BuyerAccepted)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 26
	}

	function consulta_27(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (SellerAccepted)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.SellerAccepted));  // Consulta 27
	}

	function consulta_28(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (Accepted)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Accepted));  // Consulta 28
	}

	function consulta_29(address inspector, address appraiser, uint256 offerPrice) consulta public {
		// (Active) ---MakeOffer--> (Terminated)
		require(State == StateType.Active);
		MakeOffer(inspector, appraiser, offerPrice);
		assert(!(State == StateType.Terminated));  // Consulta 29
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
