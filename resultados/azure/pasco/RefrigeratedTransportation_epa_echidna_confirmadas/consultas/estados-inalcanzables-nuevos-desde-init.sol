contract RefrigeratedTransportation {
    //Set of States
    enum StateType { Created, InTransit, Completed, OutOfCompliance}
    enum SensorType { None, Humidity, Temperature }

    //List of properties
    StateType State;
    address Owner;
    address InitiatingCounterparty;
    address Counterparty;
    address PreviousCounterparty;
    address Device;
    address SupplyChainOwner;
    address SupplyChainObserver;
    int MinHumidity;
    int MaxHumidity;
    int MinTemperature;
    int MaxTemperature;
    SensorType ComplianceSensorType;
    int ComplianceSensorReading;
    bool ComplianceStatus;
    enum ComplianceDetailEnum {NA, HumidityOutOfRange, TemperatureOutOfRange}
    ComplianceDetailEnum ComplianceDetail;
    int LastSensorUpdateTimestamp;

    function _constructor_(address device, address supplyChainOwner, address supplyChainObserver, int minHumidity, int maxHumidity, int minTemperature, int maxTemperature) el_constructor public
    {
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
        ComplianceDetail = ComplianceDetailEnum.NA;
    }

    function IngestTelemetry(int humidity, int temperature, int timestamp) fue_construido  public
    {
        // Separately check for states and sender 
        // to avoid not checking for state when the sender is the device
        // because of the logical OR
        if ( State == StateType.Completed )
        {
            revert();
        }

        if ( State == StateType.OutOfCompliance )
        {
            revert();
        }

        if (Device != msg.sender)
        {
            revert();
        }

        LastSensorUpdateTimestamp = timestamp;

        if (humidity > MaxHumidity || humidity < MinHumidity)
        {
            ComplianceSensorType = SensorType.Humidity;
            ComplianceSensorReading = humidity;
            ComplianceDetail = ComplianceDetailEnum.HumidityOutOfRange;
            ComplianceStatus = false;
        }
        else if (temperature > MaxTemperature || temperature < MinTemperature)
        {
            ComplianceSensorType = SensorType.Temperature;
            ComplianceSensorReading = temperature;
            ComplianceDetail = ComplianceDetailEnum.TemperatureOutOfRange;
            ComplianceStatus = false;
        }

        if (ComplianceStatus == false)
        {
            State = StateType.OutOfCompliance;
        }
    }

    function TransferResponsibility(address newCounterparty) fue_construido  public
    {
        // keep the state checking, message sender, and device checks separate
        // to not get cloberred by the order of evaluation for logical OR
        if ( State == StateType.Completed )
        {
            revert();
        }

        if ( State == StateType.OutOfCompliance )
        {
            revert();
        }

        if ( InitiatingCounterparty != msg.sender && Counterparty != msg.sender )
        {
            revert();
        }

        if ( newCounterparty == Device )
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
        // keep the state checking, message sender, and device checks separate
        // to not get cloberred by the order of evaluation for logical OR
        if ( State == StateType.Completed )
        {
            revert();
        }

        if ( State == StateType.OutOfCompliance )
        {
            revert();
        }

        if (Owner != msg.sender && SupplyChainOwner != msg.sender)
        {
            revert();
        }

        //Fix: Add precondition
        if ( State == StateType.Created )
        {
            revert();
        }

        State = StateType.Completed;
        PreviousCounterparty = Counterparty;
        Counterparty = address(0x0);
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (⊤) -----> (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (⊤) -----> (Complete()-TransferResponsibility(newCounterparty))
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (⊤) -----> (Complete()-IngestTelemetry(humidity, temperature, timestamp))
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (⊤) -----> (IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (⊤) -----> (Complete())
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (⊤) -----> (TransferResponsibility(newCounterparty))
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (⊤) -----> (IngestTelemetry(humidity, temperature, timestamp))
		require(true);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (⊤) -----> ()
		require(true);
		assert(!((!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
