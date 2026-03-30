contract DefectiveComponentCounter {

     //Set of States
    enum StateType {Create, ComputeTotal}

    //List of properties
    StateType State;
    address Manufacturer;
    int[12] DefectiveComponentsCount;
    int Total;

    // constructor function
    function _constructor_(int[12] memory defectiveComponentsCount) el_constructor public
    {
        Manufacturer = msg.sender;
        DefectiveComponentsCount = defectiveComponentsCount;
        Total = 0;
        State = StateType.Create;
    }

    // call this function to send a request
    function ComputeTotal() public
    {
        require(State != StateType.ComputeTotal);

        if (Manufacturer != msg.sender)
        {
            revert();
        }

        // calculate total for only the first 12 values, in case more than 12 are entered
        for (uint i = 0; i < 12; i++)
        {
            Total += DefectiveComponentsCount[i];
        }

        State = StateType.ComputeTotal;
    }

    // add the required getter function for array DefectiveComponentsCount
    function GetDefectiveComponentsCount() public returns (int[12] memory) {
        return DefectiveComponentsCount;
    }


	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (ComputeTotal) -----> (ComputeTotal habilitada)
		require(State == StateType.ComputeTotal);
		assert(!((State != StateType.ComputeTotal)));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (ComputeTotal) -----> (GetDefectiveComponentsCount habilitada)
		require(State == StateType.ComputeTotal);
		assert(!(true || true));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
