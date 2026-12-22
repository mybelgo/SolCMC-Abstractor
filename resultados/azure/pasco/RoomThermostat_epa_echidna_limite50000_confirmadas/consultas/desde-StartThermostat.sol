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
		// (StartThermostat()) ---StartThermostat--> (SetMode(mode)-SetTargetTemperature(targetTemperature)-StartThermostat())
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (((State == StateType.Created)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (StartThermostat()) ---StartThermostat--> (SetMode(mode)-SetTargetTemperature(targetTemperature))
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (StartThermostat()) ---StartThermostat--> (SetMode(mode)-StartThermostat())
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (StartThermostat()) ---StartThermostat--> (SetTargetTemperature(targetTemperature)-StartThermostat())
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (StartThermostat()) ---StartThermostat--> (SetMode(mode))
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (StartThermostat()) ---StartThermostat--> (SetTargetTemperature(targetTemperature))
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (StartThermostat()) ---StartThermostat--> (StartThermostat())
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (StartThermostat()) ---StartThermostat--> ()
		require((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))));
		StartThermostat();
		assert(!((!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
