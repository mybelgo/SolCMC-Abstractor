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

	function consulta_0(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (StartThermostat-SetTargetTemperature-SetMode)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && ((State == StateType.InUse))));  // Consulta 0
	}

	function consulta_1(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (SetTargetTemperature-SetMode)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.InUse)) && ((State == StateType.InUse)) && (!((State == StateType.Created)))));  // Consulta 1
	}

	function consulta_2(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (StartThermostat-SetMode)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && (!((State == StateType.InUse)))));  // Consulta 2
	}

	function consulta_3(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (StartThermostat-SetTargetTemperature)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.Created)) && ((State == StateType.InUse)) && (!((State == StateType.InUse)))));  // Consulta 3
	}

	function consulta_4(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (SetMode)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.InUse)) && (!((State == StateType.Created))) && (!((State == StateType.InUse)))));  // Consulta 4
	}

	function consulta_5(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (SetTargetTemperature)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.InUse)) && (!((State == StateType.Created))) && (!((State == StateType.InUse)))));  // Consulta 5
	}

	function consulta_6(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> (StartThermostat)
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!(((State == StateType.Created)) && (!((State == StateType.InUse))) && (!((State == StateType.InUse)))));  // Consulta 6
	}

	function consulta_7(address thermostatInstaller, address thermostatUser) consulta public {
		// (inicio) ---_constructor_--> ()
		require(!construido);
		_constructor_(thermostatInstaller, thermostatUser);
		assert(!((!((State == StateType.Created))) && (!((State == StateType.InUse))) && (!((State == StateType.InUse)))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
