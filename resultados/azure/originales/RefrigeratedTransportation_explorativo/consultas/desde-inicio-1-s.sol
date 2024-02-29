contract RefrigeratedTransportation {
	enum StateType {Created, InTransit, Completed, OutOfCompliance}
	enum SensorType {None, Humidity, Temperature}
	StateType public State;
	SensorType public ComplianceSensorType;
	
	address public Owner;
	address public InitiatingCounterparty;
	address public Counterparty;
	address public PreviousCounterparty;
	address public Device;
	address public SupplyChainOwner;
	address public SupplyChainObserver;
	int public MinHumidity;
	int public MaxHumidity;
	int public MinTemperature;
	int public MaxTemperature;
	int public ComplianceSensorReading;
	bool public ComplianceStatus;
	string public ComplianceDetail;
	uint public LastSensorUpdateTimestamp;
	
	
	function _constructor_(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) el_constructor public {
		ComplianceStatus = true;
		ComplianceSensorReading = -1;
		InitiatingCounterparty = msg.sender;
		Owner = InitiatingCounterparty;
		Counterparty = InitiatingCounterparty;
		Device = device;
		SupplyChainOwner = supplyChainOwner;
		SupplyChainObserver = supplyChainObserver;
		MinHumidity = minHumidity;
		MaxHumidity = maxHumidity;
		MinTemperature = minTemperature;
		MaxTemperature = maxTemperature;
		State = StateType.Created;
		ComplianceDetail = "N/A";
	}
	
	
	function IngestTelemetry(int humidity, int temperature, uint timestamp) public {
		require(State != StateType.Completed && State != StateType.OutOfCompliance);
		
		if (msg.sender != Device) { revert(); }
		
		LastSensorUpdateTimestamp = timestamp;
		
		if (humidity < MinHumidity || MaxHumidity < humidity) {
			ComplianceSensorType = SensorType.Humidity;
			ComplianceSensorReading = humidity;
			ComplianceDetail = "Humidity value out of range.";
			ComplianceStatus = false;
		} else if (temperature < MinTemperature || MaxTemperature < temperature) {
			ComplianceSensorType = SensorType.Temperature;
			ComplianceSensorReading = temperature;
			ComplianceDetail = "Temperature value out of range.";
			ComplianceStatus = false;
		}
		
		if (ComplianceStatus == false) {
			State = StateType.OutOfCompliance;
		}
	}
	
	
	function TransferResponsibility(address newCounterparty) public {
		require(State != StateType.Completed && State != StateType.OutOfCompliance);
		
		if (msg.sender != InitiatingCounterparty && msg.sender != Counterparty) { revert(); }
		if (newCounterparty == Device) { revert(); }
		
		if (State == StateType.Created) {
			State = StateType.InTransit;
		}
		PreviousCounterparty = Counterparty;
		Counterparty = newCounterparty;
	}
	
	
	function Complete() public {
		require (State != StateType.Completed && State != StateType.OutOfCompliance);
		
		if (msg.sender != Owner && msg.sender != SupplyChainOwner) { revert(); }
		
		State = StateType.Completed;
		PreviousCounterparty = Counterparty;
		Counterparty = 0x0000000000000000000000000000000000000000;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (IngestTelemetry-TransferResponsibility-Complete)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance))));  // Consulta 0
	}

	function consulta_1(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (TransferResponsibility-Complete)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 1
	}

	function consulta_2(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (IngestTelemetry-Complete)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 2
	}

	function consulta_3(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (IngestTelemetry-TransferResponsibility)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 3
	}

	function consulta_4(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (Complete)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 4
	}

	function consulta_5(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (TransferResponsibility)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 5
	}

	function consulta_6(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> (IngestTelemetry)
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 6
	}

	function consulta_7(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) consulta public {
		// (inicio) ---_constructor_--> ()
		require(!construido);
		_constructor_(device, supplyChainOwner, supplyChainObserver, minHumidity, maxHumidity, minTemperature, maxTemperature);
		assert(!((!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
