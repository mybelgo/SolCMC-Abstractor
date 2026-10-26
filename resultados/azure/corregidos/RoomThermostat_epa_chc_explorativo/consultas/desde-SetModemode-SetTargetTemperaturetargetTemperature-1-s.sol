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

	function consulta_0(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (SetMode(mode)-SetTargetTemperature(targetTemperature)-StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (((State == StateType.Created)))));  // Consulta 0
	}

	function consulta_1(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (SetMode(mode)-SetTargetTemperature(targetTemperature))
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created))))));  // Consulta 1
	}

	function consulta_2(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (SetMode(mode)-StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 2
	}

	function consulta_3(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (SetTargetTemperature(targetTemperature)-StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 3
	}

	function consulta_4(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (SetMode(mode))
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 4
	}

	function consulta_5(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (SetTargetTemperature(targetTemperature))
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 5
	}

	function consulta_6(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> (StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse))))));  // Consulta 6
	}

	function consulta_7(int targetTemperature, ModeEnum mode, int targetTemperature_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetTargetTemperature--> ()
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetTargetTemperature(targetTemperature);
		assert(!((!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 7
	}

	function consulta_8(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetMode(mode)-SetTargetTemperature(targetTemperature)-StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (((State == StateType.Created)))));  // Consulta 8
	}

	function consulta_9(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetMode(mode)-SetTargetTemperature(targetTemperature))
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created))))));  // Consulta 9
	}

	function consulta_10(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetMode(mode)-StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 10
	}

	function consulta_11(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetTargetTemperature(targetTemperature)-StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.InUse))) && (((State == StateType.Created))) && (!(((State == StateType.InUse))))));  // Consulta 11
	}

	function consulta_12(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetMode(mode))
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 12
	}

	function consulta_13(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (SetTargetTemperature(targetTemperature))
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.InUse))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 13
	}

	function consulta_14(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> (StartThermostat())
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((((State == StateType.Created))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.InUse))))));  // Consulta 14
	}

	function consulta_15(ModeEnum mode, int targetTemperature, ModeEnum mode_destino) consulta public {
		// (SetMode(mode)-SetTargetTemperature(targetTemperature)) ---SetMode--> ()
		require((((State == StateType.InUse))) && (((State == StateType.InUse))) && (!(((State == StateType.Created)))));
		SetMode(mode);
		assert(!((!(((State == StateType.InUse)))) && (!(((State == StateType.InUse)))) && (!(((State == StateType.Created))))));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
