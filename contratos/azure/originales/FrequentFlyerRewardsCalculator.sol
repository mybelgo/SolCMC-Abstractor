contract FrequentFlyerRewardsCalculator {
	enum StateType {SetFlyerAndReward, MilesAdded}
	StateType public  State;
	
	address public AirlineRepresentative;
	address public Flyer;
	uint public RewardsPerMile;
	uint[] public Miles;
	uint IndexCalculatedUpto;
	uint public TotalRewards;
	
	
	constructor(address flyer, int rewardsPerMile) {
		AirlineRepresentative = msg.sender;
		Flyer = flyer;
		RewardsPerMile = uint(rewardsPerMile);
		IndexCalculatedUpto = 0;
		TotalRewards = 0;
		State = StateType.SetFlyerAndReward;
	}
	
	
	function AddMiles(int[] memory miles) public {
		if (msg.sender != Flyer) { revert(); }
		
		for (uint i = 0; i < miles.length; i++) {
			Miles.push(uint(miles[i]));
		}
		ComputeTotalRewards();
		State = StateType.MilesAdded;
	}
	
	
	function ComputeTotalRewards() private {
		uint milesLength = uint(Miles.length);
		for (uint i = IndexCalculatedUpto; i < milesLength; i++) {
			TotalRewards += (RewardsPerMile * Miles[i]);
			IndexCalculatedUpto++;
		}
	}
	
	
	function GetMiles() public view returns (uint[] memory) {
		return Miles;
	}
}

