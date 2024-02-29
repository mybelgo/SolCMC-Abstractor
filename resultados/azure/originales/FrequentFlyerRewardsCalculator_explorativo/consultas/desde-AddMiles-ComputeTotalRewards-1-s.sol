contract FrequentFlyerRewardsCalculator {
	enum StateType {SetFlyerAndReward, MilesAdded}
	StateType public  State;
	
	address public AirlineRepresentative;
	address public Flyer;
	uint public RewardsPerMile;
	uint[] public Miles;
	uint IndexCalculatedUpto;
	uint public TotalRewards;
	
	
	function _constructor_(address flyer, int rewardsPerMile) el_constructor public {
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

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int[] memory miles) consulta public {
		// (AddMiles-ComputeTotalRewards) ---AddMiles--> (AddMiles-ComputeTotalRewards)
		require((true || true) && (true || true));
		AddMiles(miles);
		assert(!((true || true) && (true || true)));  // Consulta 0
	}

	function consulta_1(int[] memory miles) consulta public {
		// (AddMiles-ComputeTotalRewards) ---AddMiles--> (ComputeTotalRewards)
		require((true || true) && (true || true));
		AddMiles(miles);
		assert(!((true || true) && (!(true || true))));  // Consulta 1
	}

	function consulta_2(int[] memory miles) consulta public {
		// (AddMiles-ComputeTotalRewards) ---AddMiles--> (AddMiles)
		require((true || true) && (true || true));
		AddMiles(miles);
		assert(!((true || true) && (!(true || true))));  // Consulta 2
	}

	function consulta_3(int[] memory miles) consulta public {
		// (AddMiles-ComputeTotalRewards) ---AddMiles--> ()
		require((true || true) && (true || true));
		AddMiles(miles);
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (AddMiles-ComputeTotalRewards) ---ComputeTotalRewards--> (AddMiles-ComputeTotalRewards)
		require((true || true) && (true || true));
		ComputeTotalRewards();
		assert(!((true || true) && (true || true)));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (AddMiles-ComputeTotalRewards) ---ComputeTotalRewards--> (ComputeTotalRewards)
		require((true || true) && (true || true));
		ComputeTotalRewards();
		assert(!((true || true) && (!(true || true))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (AddMiles-ComputeTotalRewards) ---ComputeTotalRewards--> (AddMiles)
		require((true || true) && (true || true));
		ComputeTotalRewards();
		assert(!((true || true) && (!(true || true))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (AddMiles-ComputeTotalRewards) ---ComputeTotalRewards--> ()
		require((true || true) && (true || true));
		ComputeTotalRewards();
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
