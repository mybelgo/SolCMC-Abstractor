contract DefectiveComponentCounter {
	enum StateType {Create, ComputeTotal}
	
	StateType public State;
	address public Manufacturer;
	int[12] public DefectiveComponentsCount;
	int public Total;
	
	function _constructor_(int[12] memory defectiveComponentsCount) el_constructor public {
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

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int[12] memory defectiveComponentsCount) consulta public {
		// (inicio) ---_constructor_--> (ComputeTotal)
		require(!construido);
		_constructor_(defectiveComponentsCount);
		assert(!(((State != StateType.ComputeTotal))));  // Consulta 0
	}

	function consulta_1(int[12] memory defectiveComponentsCount) consulta public {
		// (inicio) ---_constructor_--> ()
		require(!construido);
		_constructor_(defectiveComponentsCount);
		assert(!((!((State != StateType.ComputeTotal)))));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
