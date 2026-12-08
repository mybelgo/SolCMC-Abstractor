contract BasicProvenance {

    //Set of States
    enum StateType { Created, InTransit, Completed}
    
    //List of properties
    StateType State;
    address InitiatingCounterparty;
    address Counterparty;
    address PreviousCounterparty;
    address SupplyChainOwner;
    address SupplyChainObserver;
    
    function _constructor_(address supplyChainOwner, address supplyChainObserver) el_constructor public
    {
        InitiatingCounterparty = msg.sender;
        Counterparty = InitiatingCounterparty;
        SupplyChainOwner = supplyChainOwner;
        SupplyChainObserver = supplyChainObserver;
        State = StateType.Created;
    }

    function TransferResponsibility(address newCounterparty) fue_construido  public
    {

        if (Counterparty != msg.sender || State == StateType.Completed)
        {
            revert();
        }

        if (State == StateType.Created)
        {
            State = StateType.InTransit;
        }

        PreviousCounterparty = Counterparty;
        Counterparty = newCounterparty;
    }

    function Complete() fue_construido  public
    {
        if (SupplyChainOwner != msg.sender || State == StateType.Completed)
        {
            revert();
        }

        //FIX: Add precondition
        if (State == StateType.Created)
        {
            revert();
        }

        State = StateType.Completed;
        PreviousCounterparty = Counterparty;
        Counterparty = address(0);
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address supplyChainOwner, address supplyChainObserver) consulta public {
		// (init) ---_constructor_--> (Complete()-TransferResponsibility(newCounterparty))
		require(!construido);
		_constructor_(supplyChainOwner, supplyChainObserver);
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed)))));  // Consulta 0
	}

	function consulta_1(address supplyChainOwner, address supplyChainObserver) consulta public {
		// (init) ---_constructor_--> (Complete())
		require(!construido);
		_constructor_(supplyChainOwner, supplyChainObserver);
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (!(((State != StateType.Completed))))));  // Consulta 1
	}

	function consulta_2(address supplyChainOwner, address supplyChainObserver) consulta public {
		// (init) ---_constructor_--> (TransferResponsibility(newCounterparty))
		require(!construido);
		_constructor_(supplyChainOwner, supplyChainObserver);
		assert(!((((State != StateType.Completed))) && (!(((State != StateType.Completed && State != StateType.Created))))));  // Consulta 2
	}

	function consulta_3(address supplyChainOwner, address supplyChainObserver) consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_(supplyChainOwner, supplyChainObserver);
		assert(!((!(((State != StateType.Completed && State != StateType.Created)))) && (!(((State != StateType.Completed))))));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
