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

    function StartThermostat() public
    {
        require(State == StateType.Created);

        if (Installer != msg.sender)
        {
            revert();
        }

        State = StateType.InUse;
    }

    function SetTargetTemperature(int targetTemperature) public
    {
        require(State == StateType.InUse);

        if (User != msg.sender)
        {
            revert();
        }
        TargetTemperature = targetTemperature;
    }

    function SetMode(ModeEnum mode) public
    {
        require(State == StateType.InUse);

        if (User != msg.sender)
        {
            revert();
        }
        Mode = mode;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int targetTemperature) consulta public {
		// (InUse) ---SetTargetTemperature--> (Created)
		require(State == StateType.InUse);
		SetTargetTemperature(targetTemperature);
		assert(!(State == StateType.Created));  // Consulta 0
	}

	function consulta_1(int targetTemperature) consulta public {
		// (InUse) ---SetTargetTemperature--> (InUse)
		require(State == StateType.InUse);
		SetTargetTemperature(targetTemperature);
		assert(!(State == StateType.InUse));  // Consulta 1
	}

	function consulta_2(ModeEnum mode) consulta public {
		// (InUse) ---SetMode--> (Created)
		require(State == StateType.InUse);
		SetMode(mode);
		assert(!(State == StateType.Created));  // Consulta 2
	}

	function consulta_3(ModeEnum mode) consulta public {
		// (InUse) ---SetMode--> (InUse)
		require(State == StateType.InUse);
		SetMode(mode);
		assert(!(State == StateType.InUse));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
