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
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (StartThermostat habilitada)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!((State == StateType.Created)));  // Consulta 0
	}

	function consulta_1(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (SetTargetTemperature habilitada)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!((State == StateType.InUse)));  // Consulta 1
	}

	function consulta_2(int targetTemperature) consulta public {
		// (SetTargetTemperature-SetMode) ---SetTargetTemperature--> (SetMode habilitada)
		require(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created))));
		SetTargetTemperature(targetTemperature);
		assert(!((State == StateType.InUse)));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
