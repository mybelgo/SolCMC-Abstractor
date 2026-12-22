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

	function consulta_3(address newCounterparty) consulta public {
		// (InTransit) ---TransferResponsibility--> (complemento)
		require(State == StateType.InTransit);
		TransferResponsibility(newCounterparty);
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InTransit)?1:0) + ((State == StateType.Completed)?1:0) == 0));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (InTransit) ---Complete--> (Created)
		require(State == StateType.InTransit);
		Complete();
		assert(!(State == StateType.Created));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (InTransit) ---Complete--> (InTransit)
		require(State == StateType.InTransit);
		Complete();
		assert(!(State == StateType.InTransit));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (InTransit) ---Complete--> (Completed)
		require(State == StateType.InTransit);
		Complete();
		assert(!(State == StateType.Completed));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (InTransit) ---Complete--> (complemento)
		require(State == StateType.InTransit);
		Complete();
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InTransit)?1:0) + ((State == StateType.Completed)?1:0) == 0));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
