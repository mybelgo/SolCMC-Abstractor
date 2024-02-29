contract RoomThermostat {
	enum StateType {Created, InUse}
	StateType public State;
	
	address public Installer;
	address public User;
	int public TargetTemperature;
	enum ModeEnum {Off, Cool, Heat, Auto}
	ModeEnum public  Mode;
	
	
	function _constructor_(address thermostatInstaller, address thermostatUser) el_constructor public {
		Installer = thermostatInstaller;
		User = thermostatUser;
		TargetTemperature = 70;
	}
	
	
	function StartThermostat() public {
		require(State == StateType.Created);
		
		if (msg.sender != Installer) { revert(); }
		
		State = StateType.InUse;
	}
	
	
	function SetTargetTemperature(int targetTemperature) public {
		require(State == StateType.InUse);
		
		if (msg.sender != User) { revert(); }
		
		TargetTemperature = targetTemperature;
	}
	
	
	function SetMode(ModeEnum mode) public {
		require(State == StateType.InUse);
		
		if (msg.sender != User) { revert(); }
		
		Mode = mode;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (StartThermostat-SetTargetTemperature-SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && ((State == StateType.InUse))));  // Consulta 0
	}

	function consulta_1(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (SetTargetTemperature-SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created)))));  // Consulta 1
	}

	function consulta_2(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (StartThermostat-SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && (!((State == StateType.InUse)))));  // Consulta 2
	}

	function consulta_3(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (StartThermostat-SetTargetTemperature)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && (!((State == StateType.InUse)))));  // Consulta 3
	}

	function consulta_4(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.InUse)) && (!((State == StateType.Created))) && (!((State == StateType.InUse)))));  // Consulta 4
	}

	function consulta_5(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (SetTargetTemperature)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.InUse)) && (!((State == StateType.Created))) && (!((State == StateType.InUse)))));  // Consulta 5
	}

	function consulta_6(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (StartThermostat)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!(((State == StateType.Created)) && (!((State == StateType.InUse))) && (!((State == StateType.InUse)))));  // Consulta 6
	}

	function consulta_7(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> ()
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!((!((State == StateType.Created))) && (!((State == StateType.InUse))) && (!((State == StateType.InUse)))));  // Consulta 7
	}

	function consulta_8(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (StartThermostat-SetTargetTemperature-SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && ((State == StateType.InUse))));  // Consulta 8
	}

	function consulta_9(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (SetTargetTemperature-SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created)))));  // Consulta 9
	}

	function consulta_10(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (StartThermostat-SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && (!((State == StateType.InUse)))));  // Consulta 10
	}

	function consulta_11(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (StartThermostat-SetTargetTemperature)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && (!((State == StateType.InUse)))));  // Consulta 11
	}

	function consulta_12(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (SetMode)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.InUse)) && (!((State == StateType.Created))) && (!((State == StateType.InUse)))));  // Consulta 12
	}

	function consulta_13(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (SetTargetTemperature)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.InUse)) && (!((State == StateType.Created))) && (!((State == StateType.InUse)))));  // Consulta 13
	}

	function consulta_14(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> (StartThermostat)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!(((State == StateType.Created)) && (!((State == StateType.InUse))) && (!((State == StateType.InUse)))));  // Consulta 14
	}

	function consulta_15(ModeEnum mode) consulta public {
		// (SetTargetTemperature-SetMode) ---SetMode--> ()
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetMode(mode);
		assert(!((!((State == StateType.Created))) && (!((State == StateType.InUse))) && (!((State == StateType.InUse)))));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
