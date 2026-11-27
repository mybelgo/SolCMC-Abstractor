pragma solidity 0.8.23;

contract SimpleMarketplace
{
    enum StateType { 
      ItemAvailable,
      OfferPlaced,
      Accepted
    }

    address public InstanceOwner;
    string public Description;
    int public AskingPrice;
    StateType public State;

    address public InstanceBuyer;
    int public OfferPrice;

    function _constructor_(string memory description, int price) el_constructor public
    {
        InstanceOwner = msg.sender;
        AskingPrice = price;
        Description = description;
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

        InstanceBuyer = 0x0000000000000000000000000000000000000000;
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
	modifier el_constructor { require(!construido); construido = true; delete InstanceOwner; delete Description; delete AskingPrice; delete State; delete InstanceBuyer; delete OfferPrice; _; }

	function consulta_0() consulta public {
		// (OfferPlaced) ---Reject--> (ItemAvailable)
		require(State == StateType.OfferPlaced);
		Reject();
		assert(!(State == StateType.ItemAvailable));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (OfferPlaced) ---Reject--> (OfferPlaced)
		require(State == StateType.OfferPlaced);
		Reject();
		assert(!(State == StateType.OfferPlaced));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (OfferPlaced) ---Reject--> (Accepted)
		require(State == StateType.OfferPlaced);
		Reject();
		assert(!(State == StateType.Accepted));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (OfferPlaced) ---AcceptOffer--> (ItemAvailable)
		require(State == StateType.OfferPlaced);
		AcceptOffer();
		assert(!(State == StateType.ItemAvailable));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (OfferPlaced) ---AcceptOffer--> (OfferPlaced)
		require(State == StateType.OfferPlaced);
		AcceptOffer();
		assert(!(State == StateType.OfferPlaced));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (OfferPlaced) ---AcceptOffer--> (Accepted)
		require(State == StateType.OfferPlaced);
		AcceptOffer();
		assert(!(State == StateType.Accepted));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
