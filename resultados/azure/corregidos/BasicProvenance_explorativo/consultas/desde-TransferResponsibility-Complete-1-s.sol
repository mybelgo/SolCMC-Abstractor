contract BasicProvenance {
	enum StateType {Created, InTransit, Completed}
	
	StateType public State;
	address public InitiatingCounterparty;
	address public Counterparty;
	address public PreviousCounterparty;
	address public SupplyChainOwner;
	address public SupplyChainObserver;
	
	function _constructor_(address supplyChainOwner, address supplyChainObserver) el_constructor public {
		InitiatingCounterparty = msg.sender;
		Counterparty = InitiatingCounterparty;
		SupplyChainOwner = supplyChainOwner;
		SupplyChainObserver = supplyChainObserver;
		State = StateType.Created;
	}
	
	function TransferResponsibility(address newCounterparty) public {
		require(State != StateType.Completed);
		
		if (msg.sender != Counterparty) { revert(); }
		
		if (State == StateType.Created) {
			State = StateType.InTransit;
		}
		
		PreviousCounterparty = Counterparty;
		Counterparty = newCounterparty;
	}
	
	function Complete() public {
		require(State == StateType.InTransit);
		
		if (msg.sender != SupplyChainOwner) { revert(); }
		
		State = StateType.Completed;
		PreviousCounterparty = Counterparty;
		Counterparty = 0x0000000000000000000000000000000000000000;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address newCounterparty) consulta public {
		// (TransferResponsibility-Complete) ---TransferResponsibility--> (TransferResponsibility-Complete)
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed)) && ((State == StateType.InTransit))));  // Consulta 0
	}

	function consulta_1(address newCounterparty) consulta public {
		// (TransferResponsibility-Complete) ---TransferResponsibility--> (Complete)
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		TransferResponsibility(newCounterparty);
		assert(!(((State == StateType.InTransit)) && (!((State != StateType.Completed)))));  // Consulta 1
	}

	function consulta_2(address newCounterparty) consulta public {
		// (TransferResponsibility-Complete) ---TransferResponsibility--> (TransferResponsibility)
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed)) && (!((State == StateType.InTransit)))));  // Consulta 2
	}

	function consulta_3(address newCounterparty) consulta public {
		// (TransferResponsibility-Complete) ---TransferResponsibility--> ()
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		TransferResponsibility(newCounterparty);
		assert(!((!((State != StateType.Completed))) && (!((State == StateType.InTransit)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (TransferResponsibility-Complete) ---Complete--> (TransferResponsibility-Complete)
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		Complete();
		assert(!(((State != StateType.Completed)) && ((State == StateType.InTransit))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (TransferResponsibility-Complete) ---Complete--> (Complete)
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		Complete();
		assert(!(((State == StateType.InTransit)) && (!((State != StateType.Completed)))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (TransferResponsibility-Complete) ---Complete--> (TransferResponsibility)
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		Complete();
		assert(!(((State != StateType.Completed)) && (!((State == StateType.InTransit)))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (TransferResponsibility-Complete) ---Complete--> ()
		require(((State != StateType.Completed)) && ((State == StateType.InTransit)));
		Complete();
		assert(!((!((State != StateType.Completed))) && (!((State == StateType.InTransit)))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
