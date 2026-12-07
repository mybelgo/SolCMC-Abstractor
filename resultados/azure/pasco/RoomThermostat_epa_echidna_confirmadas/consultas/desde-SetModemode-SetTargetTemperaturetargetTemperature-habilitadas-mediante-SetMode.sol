contract RoomThermostat {
    //Set of States
    enum StateType { Created, InUse}
    
    //List of properties
    StateType public State;
    address public Installer;
    address public User;
    int public TargetTemperature;
    enum ModeEnum {Off, Cool, Heat, Auto}
    ModeEnum public  Mode;
    
    function _constructor_(address thermostatInstaller, address thermostatUser) el_constructor public
    {
        Installer = thermostatInstaller;
        User = thermostatUser;
        TargetTemperature = 70;
        State = StateType.Created;
    }

    function StartThermostat() fue_construido  public
    {
        if (Installer != msg.sender || State != StateType.Created)
        {
            revert();
        }

        State = StateType.InUse;
    }

    function SetTargetTemperature(int targetTemperature) fue_construido  public
    {
        if (User != msg.sender || State != StateType.InUse)
        {
            revert();
        }
        TargetTemperature = targetTemperature;
    }

    function SetMode(ModeEnum mode) fue_construido  public
    {
        if (User != msg.sender || State != StateType.InUse)
        {
            revert();
        }
        Mode = mode;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(ModeEnum mode) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (StartThermostat deshabilitada)
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!(!(((State == StateType.Created)))));  // Consulta 0
	}

	function consulta_1(ModeEnum mode) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetTargetTemperature deshabilitada)
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!(!(((State == StateType.InUse)))));  // Consulta 1
	}

	function consulta_2(ModeEnum mode) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetMode deshabilitada)
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!(!(((State == StateType.InUse)))));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
