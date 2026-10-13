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
        if (Installer != msg.sender)
        {
            revert();
        }

        State = StateType.InUse;
    }

    function SetTargetTemperature(int targetTemperature) fue_construido  public
    {
        if (User != msg.sender)
        {
            revert();
        }
        TargetTemperature = targetTemperature;
    }

    function SetMode(ModeEnum mode) fue_construido  public
    {
        if (User != msg.sender)
        {
            revert();
        }
        Mode = mode;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete State; delete Installer; delete User; delete TargetTemperature; delete Mode; _; }

	function consulta_0(ModeEnum mode, int targetTemperature) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (StartThermostat habilitada)
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!(((State == StateType.Created))));  // Consulta 0
	}

	function consulta_1(ModeEnum mode, int targetTemperature) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetTargetTemperature habilitada)
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!(((State == StateType.InUse))));  // Consulta 1
	}

	function consulta_2(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetMode habilitada)
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!(((State == StateType.InUse))));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
