contract SimpleMarketplace {
    enum StateType { 
      ItemAvailable,
      OfferPlaced,
      Accepted
    }

    address InstanceOwner;
    int AskingPrice;
    StateType State;

    address InstanceBuyer;
    int OfferPrice;

    function _constructor_(int price) el_constructor public
    {
        InstanceOwner = msg.sender;
        AskingPrice = price;
        State = StateType.ItemAvailable;
    }

    function MakeOffer(int offerPrice) fue_construido  public
    {
        if (offerPrice == 0)
        {
            revert();
        }

        if (State != StateType.ItemAvailable)
        {
            revert();
        }
        
        if (InstanceOwner == msg.sender)
        {
            revert();
        }

        InstanceBuyer = msg.sender;
        OfferPrice = offerPrice;
        State = StateType.OfferPlaced;
    }

    function Reject() fue_construido  public
    {
        if ( State != StateType.OfferPlaced )
        {
            revert();
        }

        if (InstanceOwner != msg.sender)
        {
            revert();
        }

        InstanceBuyer = address(0);
        State = StateType.ItemAvailable;
    }

    function AcceptOffer() fue_construido  public
    {
        if ( msg.sender != InstanceOwner )
        {
            revert();
        }

        //FIX: Add precondition
        if ( State != StateType.OfferPlaced )
        {
            revert();
        }

        State = StateType.Accepted;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int price) consulta public {
		// (init) ---_constructor_--> (ItemAvailable)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.ItemAvailable));  // Consulta 0
	}

	function consulta_1(int price) consulta public {
		// (init) ---_constructor_--> (OfferPlaced)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2(int price) consulta public {
		// (init) ---_constructor_--> (Accepted)
		require(!construido);
		_constructor_(price);
		assert(!(State == StateType.Accepted));  // Consulta 2
	}

	function consulta_3(int price) consulta public {
		// (init) ---_constructor_--> (complemento)
		require(!construido);
		_constructor_(price);
		assert(!(0 + ((State == StateType.ItemAvailable)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.Accepted)?1:0) == 0));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
