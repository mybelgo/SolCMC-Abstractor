contract DefectiveComponentCounter {
	enum StateType {Create, ComputeTotal}
	
	StateType public State;
	address public Manufacturer;
	int[12] public DefectiveComponentsCount;
	int public Total;
	
	constructor(int[12] memory defectiveComponentsCount) {
		Manufacturer = msg.sender;
		DefectiveComponentsCount = defectiveComponentsCount;
		Total = 0;
		State = StateType.Create;
	}
	
	function ComputeTotal() public {
		require(State != StateType.ComputeTotal);
		
		if (msg.sender != Manufacturer) { revert(); }
		
		for (uint i = 0; i < 12; i++) {
			Total += DefectiveComponentsCount[i];
		}
		
		State = StateType.ComputeTotal;
	}
	
	function GetDefectiveComponentsCount() public view returns (int[12] memory) {
		return DefectiveComponentsCount;
	}
}

