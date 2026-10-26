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
        if (Counterparty != msg.sender)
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
        if (SupplyChainOwner != msg.sender)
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

	function consulta_0(address newCounterparty, address newCounterparty_destino) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete()-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed)))));  // Consulta 0
	}

	function consulta_1(address newCounterparty, address newCounterparty_destino) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete())
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (!(((State != StateType.Completed))))));  // Consulta 1
	}

	function consulta_2(address newCounterparty, address newCounterparty_destino) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed))) && (!(((State != StateType.Completed && State != StateType.Created))))));  // Consulta 2
	}

	function consulta_3(address newCounterparty, address newCounterparty_destino) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> ()
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		TransferResponsibility(newCounterparty);
		assert(!((!(((State != StateType.Completed && State != StateType.Created)))) && (!(((State != StateType.Completed))))));  // Consulta 3
	}

	function consulta_4(address newCounterparty) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---Complete--> (Complete()-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed)))));  // Consulta 4
	}

	function consulta_5(address newCounterparty) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---Complete--> (Complete())
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (!(((State != StateType.Completed))))));  // Consulta 5
	}

	function consulta_6(address newCounterparty) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---Complete--> (TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		Complete();
		assert(!((((State != StateType.Completed))) && (!(((State != StateType.Completed && State != StateType.Created))))));  // Consulta 6
	}

	function consulta_7(address newCounterparty) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---Complete--> ()
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		Complete();
		assert(!((!(((State != StateType.Completed && State != StateType.Created)))) && (!(((State != StateType.Completed))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
