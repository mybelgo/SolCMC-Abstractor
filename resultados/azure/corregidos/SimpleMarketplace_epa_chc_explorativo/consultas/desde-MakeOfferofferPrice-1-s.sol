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
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (AcceptOffer()-MakeOffer(offerPrice)-Reject())
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced)))));  // Consulta 0
	}

	function consulta_1(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (AcceptOffer()-Reject())
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 1
	}

	function consulta_2(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (AcceptOffer()-MakeOffer(offerPrice))
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 2
	}

	function consulta_3(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (MakeOffer(offerPrice)-Reject())
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 3
	}

	function consulta_4(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (AcceptOffer())
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 4
	}

	function consulta_5(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (Reject())
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 5
	}

	function consulta_6(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> (MakeOffer(offerPrice))
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 6
	}

	function consulta_7(int offerPrice, int offerPrice_destino) consulta public {
		// (MakeOffer(offerPrice)) ---MakeOffer--> ()
		require((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced)))));
		MakeOffer(offerPrice);
		assert(!((!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
