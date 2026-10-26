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
        if (Owner != msg.sender && SupplyChainOwner != msg.sender)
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

	function consulta_0(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 0
	}

	function consulta_1(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (Complete()-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 1
	}

	function consulta_2(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (Complete()-IngestTelemetry(humidity, temperature, timestamp))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 2
	}

	function consulta_3(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))))));  // Consulta 3
	}

	function consulta_4(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (Complete())
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 4
	}

	function consulta_5(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 5
	}

	function consulta_6(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (IngestTelemetry(humidity, temperature, timestamp))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 6
	}

	function consulta_7(int humidity, int temperature, int timestamp, address newCounterparty, int humidity_destino, int temperature_destino, int timestamp_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> ()
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 7
	}

	function consulta_8(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 8
	}

	function consulta_9(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete()-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 9
	}

	function consulta_10(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete()-IngestTelemetry(humidity, temperature, timestamp))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 10
	}

	function consulta_11(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))))));  // Consulta 11
	}

	function consulta_12(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete())
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 12
	}

	function consulta_13(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 13
	}

	function consulta_14(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (IngestTelemetry(humidity, temperature, timestamp))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 14
	}

	function consulta_15(address newCounterparty, int humidity, int temperature, int timestamp, address newCounterparty_destino) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> ()
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 15
	}

	function consulta_16(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 16
	}

	function consulta_17(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (Complete()-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 17
	}

	function consulta_18(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (Complete()-IngestTelemetry(humidity, temperature, timestamp))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 18
	}

	function consulta_19(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))))));  // Consulta 19
	}

	function consulta_20(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (Complete())
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 20
	}

	function consulta_21(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 21
	}

	function consulta_22(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> (IngestTelemetry(humidity, temperature, timestamp))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 22
	}

	function consulta_23(int humidity, int temperature, int timestamp, address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> ()
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 23
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
