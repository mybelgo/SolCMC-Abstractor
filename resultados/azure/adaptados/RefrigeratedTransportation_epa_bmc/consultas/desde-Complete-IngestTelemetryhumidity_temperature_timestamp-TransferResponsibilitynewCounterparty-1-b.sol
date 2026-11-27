pragma solidity 0.8.23;

contract RefrigeratedTransportation
{
    //Set of States
    enum StateType { Created, InTransit, Completed, OutOfCompliance}
    enum SensorType { None, Humidity, Temperature }

    //List of properties
    StateType public  State;
    address public  Owner;
    address public  InitiatingCounterparty;
    address public  Counterparty;
    address public  PreviousCounterparty;
    address public  Device;
    address public  SupplyChainOwner;
    address public  SupplyChainObserver;
    int public  MinHumidity;
    int public  MaxHumidity;
    int public  MinTemperature;
    int public  MaxTemperature;
    SensorType public  ComplianceSensorType;
    int public  ComplianceSensorReading;
    bool public  ComplianceStatus;
    string public  ComplianceDetail;
    int public  LastSensorUpdateTimestamp;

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
        ComplianceDetail = "N/A";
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
            ComplianceDetail = "Humidity value out of range.";
            ComplianceStatus = false;
        }
        else if (temperature > MaxTemperature || temperature < MinTemperature)
        {
            ComplianceSensorType = SensorType.Temperature;
            ComplianceSensorReading = temperature;
            ComplianceDetail = "Temperature value out of range.";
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

        State = StateType.Completed;
        PreviousCounterparty = Counterparty;
        Counterparty = 0x0000000000000000000000000000000000000000;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete State; delete Owner; delete InitiatingCounterparty; delete Counterparty; delete PreviousCounterparty; delete Device; delete SupplyChainOwner; delete SupplyChainObserver; delete MinHumidity; delete MaxHumidity; delete MinTemperature; delete MaxTemperature; delete ComplianceSensorType; delete ComplianceSensorReading; delete ComplianceStatus; delete ComplianceDetail; delete LastSensorUpdateTimestamp; _; }

	function consulta_0(int humidity, int temperature, int timestamp) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 0
	}

	function consulta_1(int humidity, int temperature, int timestamp) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> (IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))))));  // Consulta 1
	}

	function consulta_2(int humidity, int temperature, int timestamp) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---IngestTelemetry--> ()
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		IngestTelemetry(humidity, temperature, timestamp);
		assert(!((!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 2
	}

	function consulta_3(address newCounterparty) consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---TransferResponsibility--> (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty))
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		TransferResponsibility(newCounterparty);
		assert(!((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Complete()-IngestTelemetry(humidity, temperature, timestamp)-TransferResponsibility(newCounterparty)) ---Complete--> ()
		require((((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))) && (((State != StateType.Completed && State != StateType.OutOfCompliance))));
		Complete();
		assert(!((!(((State != StateType.Completed && State != StateType.OutOfCompliance && State != StateType.Created)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance)))) && (!(((State != StateType.Completed && State != StateType.OutOfCompliance))))));  // Consulta 4
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
