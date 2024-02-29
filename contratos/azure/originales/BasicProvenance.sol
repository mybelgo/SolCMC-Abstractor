contract BasicProvenance {
	enum StateType {Created, InTransit, Completed}
	
	StateType public State;
	address public InitiatingCounterparty;
	address public Counterparty;
	address public PreviousCounterparty;
	address public SupplyChainOwner;
	address public SupplyChainObserver;
	
	constructor(address supplyChainOwner, address supplyChainObserver) {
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
		require(State != StateType.Completed);
		
		if (msg.sender != SupplyChainOwner) { revert(); }
		
		State = StateType.Completed;
		PreviousCounterparty = Counterparty;
		Counterparty = 0x0000000000000000000000000000000000000000;
	}
}

