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

        State = StateType.Accepted;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete InstanceOwner; delete AskingPrice; delete State; delete InstanceBuyer; delete OfferPrice; _; }

	function consulta_0(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (MakeOffer habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!(((State == StateType.ItemAvailable))));  // Consulta 0
	}

	function consulta_1(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (Reject habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced))));  // Consulta 1
	}

	function consulta_2(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (AcceptOffer habilitada)
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!(((State == StateType.OfferPlaced))));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
