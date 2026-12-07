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

	function consulta_0(int offerPrice) consulta public {
		// (ItemAvailable) ---MakeOffer--> (ItemAvailable)
		require(State == StateType.ItemAvailable);
		MakeOffer(offerPrice);
		assert(!(State == StateType.ItemAvailable));  // Consulta 0
	}

	function consulta_1(int offerPrice) consulta public {
		// (ItemAvailable) ---MakeOffer--> (OfferPlaced)
		require(State == StateType.ItemAvailable);
		MakeOffer(offerPrice);
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2(int offerPrice) consulta public {
		// (ItemAvailable) ---MakeOffer--> (Accepted)
		require(State == StateType.ItemAvailable);
		MakeOffer(offerPrice);
		assert(!(State == StateType.Accepted));  // Consulta 2
	}

	function consulta_3(int offerPrice) consulta public {
		// (ItemAvailable) ---MakeOffer--> (complemento)
		require(State == StateType.ItemAvailable);
		MakeOffer(offerPrice);
		assert(!(0 + ((State == StateType.ItemAvailable)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.Accepted)?1:0) == 0));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (ItemAvailable) ---Reject--> (ItemAvailable)
		require(State == StateType.ItemAvailable);
		Reject();
		assert(!(State == StateType.ItemAvailable));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (ItemAvailable) ---Reject--> (OfferPlaced)
		require(State == StateType.ItemAvailable);
		Reject();
		assert(!(State == StateType.OfferPlaced));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (ItemAvailable) ---Reject--> (Accepted)
		require(State == StateType.ItemAvailable);
		Reject();
		assert(!(State == StateType.Accepted));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (ItemAvailable) ---Reject--> (complemento)
		require(State == StateType.ItemAvailable);
		Reject();
		assert(!(0 + ((State == StateType.ItemAvailable)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.Accepted)?1:0) == 0));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (ItemAvailable) ---AcceptOffer--> (ItemAvailable)
		require(State == StateType.ItemAvailable);
		AcceptOffer();
		assert(!(State == StateType.ItemAvailable));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (ItemAvailable) ---AcceptOffer--> (OfferPlaced)
		require(State == StateType.ItemAvailable);
		AcceptOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (ItemAvailable) ---AcceptOffer--> (Accepted)
		require(State == StateType.ItemAvailable);
		AcceptOffer();
		assert(!(State == StateType.Accepted));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (ItemAvailable) ---AcceptOffer--> (complemento)
		require(State == StateType.ItemAvailable);
		AcceptOffer();
		assert(!(0 + ((State == StateType.ItemAvailable)?1:0) + ((State == StateType.OfferPlaced)?1:0) + ((State == StateType.Accepted)?1:0) == 0));  // Consulta 11
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
