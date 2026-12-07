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

	function consulta_0() consulta public {
		// (InUse) ---StartThermostat--> (Created)
		require(State == StateType.InUse);
		StartThermostat();
		assert(!(State == StateType.Created));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (InUse) ---StartThermostat--> (InUse)
		require(State == StateType.InUse);
		StartThermostat();
		assert(!(State == StateType.InUse));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (InUse) ---StartThermostat--> (complemento)
		require(State == StateType.InUse);
		StartThermostat();
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InUse)?1:0) == 0));  // Consulta 2
	}

	function consulta_3(int targetTemperature) consulta public {
		// (InUse) ---SetTargetTemperature--> (Created)
		require(State == StateType.InUse);
		SetTargetTemperature(targetTemperature);
		assert(!(State == StateType.Created));  // Consulta 3
	}

	function consulta_4(int targetTemperature) consulta public {
		// (InUse) ---SetTargetTemperature--> (InUse)
		require(State == StateType.InUse);
		SetTargetTemperature(targetTemperature);
		assert(!(State == StateType.InUse));  // Consulta 4
	}

	function consulta_5(int targetTemperature) consulta public {
		// (InUse) ---SetTargetTemperature--> (complemento)
		require(State == StateType.InUse);
		SetTargetTemperature(targetTemperature);
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InUse)?1:0) == 0));  // Consulta 5
	}

	function consulta_6(ModeEnum mode) consulta public {
		// (InUse) ---SetMode--> (Created)
		require(State == StateType.InUse);
		SetMode(mode);
		assert(!(State == StateType.Created));  // Consulta 6
	}

	function consulta_7(ModeEnum mode) consulta public {
		// (InUse) ---SetMode--> (InUse)
		require(State == StateType.InUse);
		SetMode(mode);
		assert(!(State == StateType.InUse));  // Consulta 7
	}

	function consulta_8(ModeEnum mode) consulta public {
		// (InUse) ---SetMode--> (complemento)
		require(State == StateType.InUse);
		SetMode(mode);
		assert(!(0 + ((State == StateType.Created)?1:0) + ((State == StateType.InUse)?1:0) == 0));  // Consulta 8
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
