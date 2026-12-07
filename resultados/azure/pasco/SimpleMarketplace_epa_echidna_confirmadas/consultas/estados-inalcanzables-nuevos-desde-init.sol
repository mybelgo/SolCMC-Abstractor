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

	function consulta_0() consulta public {
		// (⊤) -----> (AcceptOffer()-MakeOffer(offerPrice)-Reject())
		require(true);
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (⊤) -----> (AcceptOffer()-Reject())
		require(true);
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (⊤) -----> (AcceptOffer()-MakeOffer(offerPrice))
		require(true);
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (⊤) -----> (MakeOffer(offerPrice)-Reject())
		require(true);
		assert(!((((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (⊤) -----> (AcceptOffer())
		require(true);
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (⊤) -----> (Reject())
		require(true);
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (⊤) -----> (MakeOffer(offerPrice))
		require(true);
		assert(!((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (⊤) -----> ()
		require(true);
		assert(!((!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
