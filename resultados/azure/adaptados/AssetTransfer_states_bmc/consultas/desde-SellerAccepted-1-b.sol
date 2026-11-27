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
		// (SellerAccepted) ---Accept--> (Active)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.Active));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (SellerAccepted) ---Accept--> (OfferPlaced)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (SellerAccepted) ---Accept--> (PendingInspection)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.PendingInspection));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (SellerAccepted) ---Accept--> (Inspected)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.Inspected));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (SellerAccepted) ---Accept--> (Appraised)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.Appraised));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (SellerAccepted) ---Accept--> (NotionalAcceptance)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (SellerAccepted) ---Accept--> (BuyerAccepted)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (SellerAccepted) ---Accept--> (SellerAccepted)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.SellerAccepted));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (SellerAccepted) ---Accept--> (Accepted)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.Accepted));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (SellerAccepted) ---Accept--> (Terminated)
		require(State == StateType.SellerAccepted);
		Accept();
		assert(!(State == StateType.Terminated));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (SellerAccepted) ---RescindOffer--> (Active)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.Active));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (SellerAccepted) ---RescindOffer--> (OfferPlaced)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (SellerAccepted) ---RescindOffer--> (PendingInspection)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.PendingInspection));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (SellerAccepted) ---RescindOffer--> (Inspected)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.Inspected));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (SellerAccepted) ---RescindOffer--> (Appraised)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.Appraised));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (SellerAccepted) ---RescindOffer--> (NotionalAcceptance)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (SellerAccepted) ---RescindOffer--> (BuyerAccepted)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.BuyerAccepted));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (SellerAccepted) ---RescindOffer--> (SellerAccepted)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.SellerAccepted));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (SellerAccepted) ---RescindOffer--> (Accepted)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.Accepted));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (SellerAccepted) ---RescindOffer--> (Terminated)
		require(State == StateType.SellerAccepted);
		RescindOffer();
		assert(!(State == StateType.Terminated));  // Consulta 19
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
