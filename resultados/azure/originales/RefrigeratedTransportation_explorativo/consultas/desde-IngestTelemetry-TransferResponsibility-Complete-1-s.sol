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

	function consulta_0(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (IngestTelemetry-TransferResponsibility-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance))));  // Consulta 0
	}

	function consulta_1(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (TransferResponsibility-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 1
	}

	function consulta_2(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (IngestTelemetry-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 2
	}

	function consulta_3(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (IngestTelemetry-TransferResponsibility)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 3
	}

	function consulta_4(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 4
	}

	function consulta_5(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (TransferResponsibility)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 5
	}

	function consulta_6(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> (IngestTelemetry)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 6
	}

	function consulta_7(int humidity, int temperature, uint timestamp) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---IngestTelemetry--> ()
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 7
	}

	function consulta_8(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (IngestTelemetry-TransferResponsibility-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance))));  // Consulta 8
	}

	function consulta_9(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (TransferResponsibility-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 9
	}

	function consulta_10(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (IngestTelemetry-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 10
	}

	function consulta_11(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (IngestTelemetry-TransferResponsibility)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 11
	}

	function consulta_12(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 12
	}

	function consulta_13(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (TransferResponsibility)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 13
	}

	function consulta_14(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> (IngestTelemetry)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 14
	}

	function consulta_15(address newCounterparty) consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---TransferResponsibility--> ()
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		TransferResponsibility(newCounterparty);
		assert(!((!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (IngestTelemetry-TransferResponsibility-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (TransferResponsibility-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (IngestTelemetry-Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (IngestTelemetry-TransferResponsibility)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (Complete)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (TransferResponsibility)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> (IngestTelemetry)
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!(((State != StateType.Completed && State != StateType.OutOfCompliance)) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (IngestTelemetry-TransferResponsibility-Complete) ---Complete--> ()
		require(((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)) && ((State != StateType.Completed && State != StateType.OutOfCompliance)));
		Complete();
		assert(!((!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 23
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
