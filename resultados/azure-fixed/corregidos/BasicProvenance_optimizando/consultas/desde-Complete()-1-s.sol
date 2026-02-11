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

    function TransferResponsibility(address newCounterparty) public
    {
        require(Counterparty == msg.sender);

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

    function Complete() public
    {
        require(SupplyChainOwner == msg.sender);

        if (SupplyChainOwner != msg.sender || State == StateType.Completed)
        {
            revert();
        }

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

	function consulta_0() consulta public {
		// (Complete()) ---Complete--> (Complete()-TransferResponsibility(newCounterparty))
		require(((SupplyChainOwner == msg.sender)) && (!((Counterparty == msg.sender))));
		Complete();
		assert(!(((SupplyChainOwner == msg.sender)) && ((Counterparty == msg.sender))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Complete()) ---Complete--> (Complete())
		require(((SupplyChainOwner == msg.sender)) && (!((Counterparty == msg.sender))));
		Complete();
		assert(!(((SupplyChainOwner == msg.sender)) && (!((Counterparty == msg.sender)))));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
