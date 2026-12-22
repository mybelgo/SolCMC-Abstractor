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

	function consulta_0(uint256 price) consulta public {
		// (init) ---_constructor_--> (Active)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.Active));  // Consulta 0
	}

	function consulta_1(uint256 price) consulta public {
		// (init) ---_constructor_--> (OfferPlaced)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2(uint256 price) consulta public {
		// (init) ---_constructor_--> (PendingInspection)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.PendingInspection));  // Consulta 2
	}

	function consulta_3(uint256 price) consulta public {
		// (init) ---_constructor_--> (Inspected)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.Inspected));  // Consulta 3
	}

	function consulta_4(uint256 price) consulta public {
		// (init) ---_constructor_--> (Appraised)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.Appraised));  // Consulta 4
	}

	function consulta_5(uint256 price) consulta public {
		// (init) ---_constructor_--> (NotionalAcceptance)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.NotionalAcceptance));  // Consulta 5
	}

	function consulta_6(uint256 price) consulta public {
		// (init) ---_constructor_--> (BuyerAccepted)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.BuyerAccepted));  // Consulta 6
	}

	function consulta_7(uint256 price) consulta public {
		// (init) ---_constructor_--> (SellerAccepted)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.SellerAccepted));  // Consulta 7
	}

	function consulta_8(uint256 price) consulta public {
		// (init) ---_constructor_--> (Accepted)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.Accepted));  // Consulta 8
	}

	function consulta_9(uint256 price) consulta public {
		// (init) ---_constructor_--> (Terminated)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.Terminated));  // Consulta 9
	}

	function consulta_10(uint256 price) consulta public {
		// (init) ---_constructor_--> (complemento)
		require(!construido);
		_constructor_(price);
		assert(!(0 + ((State == StateType.Active)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.PendingInspection)?1:0) + ((State == StateType.Inspected)?1:0) + ((State == StateType.Appraised)?1:0) + ((State == StateType.NotionalAcceptance)?1:0) + ((State == StateType.BuyerAccepted)?1:0) + ((State == StateType.SellerAccepted)?1:0) + ((State == StateType.Accepted)?1:0) + ((State == StateType.Terminated)?1:0) == 0));  // Consulta 10
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
