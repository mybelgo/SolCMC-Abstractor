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

	function consulta_0(int humidity, int temperature, int timestamp) consulta public {
		// (OutOfCompliance) ---IngestTelemetry--> (Created)
		require(State == StateType.OutOfCompliance);
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(State == StateType.Created));  // Consulta 0
	}

	function consulta_1(int humidity, int temperature, int timestamp) consulta public {
		// (OutOfCompliance) ---IngestTelemetry--> (InTransit)
		require(State == StateType.OutOfCompliance);
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(State == StateType.InTransit));  // Consulta 1
	}

	function consulta_2(int humidity, int temperature, int timestamp) consulta public {
		// (OutOfCompliance) ---IngestTelemetry--> (Completed)
		require(State == StateType.OutOfCompliance);
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(State == StateType.Completed));  // Consulta 2
	}

	function consulta_3(int humidity, int temperature, int timestamp) consulta public {
		// (OutOfCompliance) ---IngestTelemetry--> (OutOfCompliance)
		require(State == StateType.OutOfCompliance);
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(State == StateType.OutOfCompliance));  // Consulta 3
	}

	function consulta_4(int humidity, int temperature, int timestamp) consulta public {
		// (OutOfCompliance) ---IngestTelemetry--> (complemento)
		require(State == StateType.OutOfCompliance);
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InTransit)?1:0) + ((State == StateType.Completed)?1:0) + ((State == StateType.OutOfCompliance)?1:0) == 0));  // Consulta 4
	}

	function consulta_5(address newCounterparty) consulta public {
		// (OutOfCompliance) ---TransferResponsibility--> (Created)
		require(State == StateType.OutOfCompliance);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.Created));  // Consulta 5
	}

	function consulta_6(address newCounterparty) consulta public {
		// (OutOfCompliance) ---TransferResponsibility--> (InTransit)
		require(State == StateType.OutOfCompliance);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.InTransit));  // Consulta 6
	}

	function consulta_7(address newCounterparty) consulta public {
		// (OutOfCompliance) ---TransferResponsibility--> (Completed)
		require(State == StateType.OutOfCompliance);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.Completed));  // Consulta 7
	}

	function consulta_8(address newCounterparty) consulta public {
		// (OutOfCompliance) ---TransferResponsibility--> (OutOfCompliance)
		require(State == StateType.OutOfCompliance);
		TransferResponsibility(newCounterparty);
		assert(!(State == StateType.OutOfCompliance));  // Consulta 8
	}

	function consulta_9(address newCounterparty) consulta public {
		// (OutOfCompliance) ---TransferResponsibility--> (complemento)
		require(State == StateType.OutOfCompliance);
		TransferResponsibility(newCounterparty);
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InTransit)?1:0) + ((State == StateType.Completed)?1:0) + ((State == StateType.OutOfCompliance)?1:0) == 0));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (OutOfCompliance) ---Complete--> (Created)
		require(State == StateType.OutOfCompliance);
		Complete();
		assert(!(State == StateType.Created));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (OutOfCompliance) ---Complete--> (InTransit)
		require(State == StateType.OutOfCompliance);
		Complete();
		assert(!(State == StateType.InTransit));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (OutOfCompliance) ---Complete--> (Completed)
		require(State == StateType.OutOfCompliance);
		Complete();
		assert(!(State == StateType.Completed));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (OutOfCompliance) ---Complete--> (OutOfCompliance)
		require(State == StateType.OutOfCompliance);
		Complete();
		assert(!(State == StateType.OutOfCompliance));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (OutOfCompliance) ---Complete--> (complemento)
		require(State == StateType.OutOfCompliance);
		Complete();
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InTransit)?1:0) + ((State == StateType.Completed)?1:0) + ((State == StateType.OutOfCompliance)?1:0) == 0));  // Consulta 14
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
