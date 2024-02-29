contract RoomThermostat {
	enum StateType {Created, InUse}
	StateType public State;
	
	address public Installer;
	address public User;
	int public TargetTemperature;
	enum ModeEnum {Off, Cool, Heat, Auto}
	ModeEnum public  Mode;
	
	
	constructor(address thermostatInstaller, address thermostatUser) {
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
}

