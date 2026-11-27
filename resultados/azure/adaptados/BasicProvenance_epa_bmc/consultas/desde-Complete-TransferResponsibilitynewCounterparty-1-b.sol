pragma solidity 0.8.23;

contract BasicProvenance
{

    //Set of States
    enum StateType { Created, InTransit, Completed}
    
    //List of properties
    StateType public  State;
    address public  InitiatingCounterparty;
    address public  Counterparty;
    address public  PreviousCounterparty;
    address public  SupplyChainOwner;
    address public  SupplyChainObserver;
    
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

        State = StateType.Completed;
        PreviousCounterparty = Counterparty;
        Counterparty = 0x0000000000000000000000000000000000000000;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete State; delete InitiatingCounterparty; delete Counterparty; delete PreviousCounterparty; delete SupplyChainOwner; delete SupplyChainObserver; _; }

	function consulta_0(address newCounterparty) consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete()-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Complete()-TransferResponsibility(newCounterparty)) ---Complete--> ()
		require((((State != StateType.Completed && State != StateType.Created))) && (((State != StateType.Completed))));
		Complete();
		assert(!((!(((State != StateType.Completed && State != StateType.Created)))) && (!(((State != StateType.Completed))))));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
