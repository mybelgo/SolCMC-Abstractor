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

	function consulta_0(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (AcceptOffer()-MakeOffer(offerPrice)-Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced)))));  // Consulta 0
	}

	function consulta_1(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (AcceptOffer()-Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 1
	}

	function consulta_2(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (AcceptOffer()-MakeOffer(offerPrice))
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 2
	}

	function consulta_3(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (MakeOffer(offerPrice)-Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 3
	}

	function consulta_4(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (AcceptOffer())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 4
	}

	function consulta_5(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 5
	}

	function consulta_6(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> (MakeOffer(offerPrice))
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 6
	}

	function consulta_7(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---Reject--> ()
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		Reject();
		assert(!((!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 7
	}

	function consulta_8(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (AcceptOffer()-MakeOffer(offerPrice)-Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced)))));  // Consulta 8
	}

	function consulta_9(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (AcceptOffer()-Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 9
	}

	function consulta_10(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (AcceptOffer()-MakeOffer(offerPrice))
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.OfferPlaced))) && (((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 10
	}

	function consulta_11(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (MakeOffer(offerPrice)-Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.ItemAvailable))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 11
	}

	function consulta_12(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (AcceptOffer())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 12
	}

	function consulta_13(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (Reject())
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.OfferPlaced))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable))))));  // Consulta 13
	}

	function consulta_14(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> (MakeOffer(offerPrice))
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((((State == StateType.ItemAvailable))) && (!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 14
	}

	function consulta_15(int offerPrice) consulta public {
		// (AcceptOffer()-Reject()) ---AcceptOffer--> ()
		require((((State == StateType.OfferPlaced))) && (((State == StateType.OfferPlaced))) && (!(((State == StateType.ItemAvailable)))));
		AcceptOffer();
		assert(!((!(((State == StateType.OfferPlaced)))) && (!(((State == StateType.ItemAvailable)))) && (!(((State == StateType.OfferPlaced))))));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
