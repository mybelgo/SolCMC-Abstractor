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
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address thermostatInstaller, address thermostatUser, ModeEnum mode, int targetTemperature) consulta public {
		// (init) ---_constructor_--> (SetMode(mode)-SetTargetTemperature(targetTemperature)-StartThermostat())
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (((State == StateType.Created)))));  // Consulta 0
	}

	function consulta_1(address thermostatInstaller, address thermostatUser, ModeEnum mode, int targetTemperature) consulta public {
		// (init) ---_constructor_--> (SetMode(mode)-SetTargetTemperature(targetTemperature))
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created))))));  // Consulta 1
	}

	function consulta_2(address thermostatInstaller, address thermostatUser, ModeEnum mode, int targetTemperature) consulta public {
		// (init) ---_constructor_--> (SetMode(mode)-StartThermostat())
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 2
	}

	function consulta_3(address thermostatInstaller, address thermostatUser, int targetTemperature, ModeEnum mode) consulta public {
		// (init) ---_constructor_--> (SetTargetTemperature(targetTemperature)-StartThermostat())
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 3
	}

	function consulta_4(address thermostatInstaller, address thermostatUser, ModeEnum mode, int targetTemperature) consulta public {
		// (init) ---_constructor_--> (SetMode(mode))
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 4
	}

	function consulta_5(address thermostatInstaller, address thermostatUser, int targetTemperature, ModeEnum mode) consulta public {
		// (init) ---_constructor_--> (SetTargetTemperature(targetTemperature))
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 5
	}

	function consulta_6(address thermostatInstaller, address thermostatUser, ModeEnum mode, int targetTemperature) consulta public {
		// (init) ---_constructor_--> (StartThermostat())
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse))))));  // Consulta 6
	}

	function consulta_7(address thermostatInstaller, address thermostatUser, ModeEnum mode, int targetTemperature) consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
