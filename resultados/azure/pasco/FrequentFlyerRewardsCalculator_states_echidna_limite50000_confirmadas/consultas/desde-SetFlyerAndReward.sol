// https://github.com/j-godoy/PASCo/blob/main/Contracts/FrequentFlyerRewardsCalculator.sol

contract FrequentFlyerRewardsCalculator {
     //Set of States
    enum StateType {SetFlyerAndReward, MilesAdded}

    //List of properties
    StateType public  State;
    address public  AirlineRepresentative;
    address public  Flyer;
    uint public RewardsPerMile;
    uint[] public Miles;
    uint IndexCalculatedUpto;
    uint public TotalRewards;

    // constructor function
    function _constructor_(address flyer, int rewardsPerMile) el_constructor public
    {
        AirlineRepresentative = msg.sender;
        Flyer = flyer;
        RewardsPerMile = uint(rewardsPerMile);
        IndexCalculatedUpto = 0;
        TotalRewards = 0;
        State = StateType.SetFlyerAndReward;
    }

    // call this function to add miles
    function AddMiles(int[] memory miles) fue_construido  public
    {
        if (Flyer != msg.sender)
        {
            revert();
        }

        for (uint i = 0; i < miles.length; i++)
        {
            Miles.push(uint(miles[i]));
        }

        ComputeTotalRewards();

        State = StateType.MilesAdded;
    }

    function ComputeTotalRewards() fue_construido  internal
    {
        // make length uint compatible
        uint milesLength = uint(Miles.length);
        for (uint i = IndexCalculatedUpto; i < milesLength; i++)
        {
            TotalRewards += (RewardsPerMile * Miles[i]);
            IndexCalculatedUpto++;
        }
    }

    function GetMiles() fue_construido  internal view returns (uint[] memory) {
        return Miles;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int[] memory miles) consulta public {
		// (SetFlyerAndReward) ---AddMiles--> (SetFlyerAndReward)
		require(State == StateType.SetFlyerAndReward);
		AddMiles(miles);
		assert(!(State == StateType.SetFlyerAndReward));  // Consulta 0
	}

	function consulta_1(int[] memory miles) consulta public {
		// (SetFlyerAndReward) ---AddMiles--> (MilesAdded)
		require(State == StateType.SetFlyerAndReward);
		AddMiles(miles);
		assert(!(State == StateType.MilesAdded));  // Consulta 1
	}

	function consulta_2(int[] memory miles) consulta public {
		// (SetFlyerAndReward) ---AddMiles--> (complemento)
		require(State == StateType.SetFlyerAndReward);
		AddMiles(miles);
		assert(!(0 + ((State == StateType.SetFlyerAndReward)?1:0) + ((State == StateType.MilesAdded)?1:0) == 0));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
