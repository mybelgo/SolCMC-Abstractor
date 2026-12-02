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
	modifier el_constructor { require(!construido); construido = true; delete State; delete InitiatingCounterparty; delete Counterparty; delete PreviousCounterparty; delete SupplyChainOwner; delete SupplyChainObserver; _; }

	function consulta_0(address newCounterparty) consulta public {
		// (InTransit) ---TransferResponsibility--> (Created)
		require(State == StateType.InTransit);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.Created));  // Consulta 0
	}

	function consulta_1(address newCounterparty) consulta public {
		// (InTransit) ---TransferResponsibility--> (InTransit)
		require(State == StateType.InTransit);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.InTransit));  // Consulta 1
	}

	function consulta_2(address newCounterparty) consulta public {
		// (InTransit) ---TransferResponsibility--> (Completed)
		require(State == StateType.InTransit);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.Completed));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (InTransit) ---Complete--> (Created)
		require(State == StateType.InTransit);
		Complete();
		assert(!(State == StateType.Created));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (InTransit) ---Complete--> (InTransit)
		require(State == StateType.InTransit);
		Complete();
		assert(!(State == StateType.InTransit));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (InTransit) ---Complete--> (Completed)
		require(State == StateType.InTransit);
		Complete();
		assert(!(State == StateType.Completed));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
