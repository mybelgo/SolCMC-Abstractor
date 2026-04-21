contract Stack {
    enum StateType { Empty, Normal, MoreThan50 }

    uint size;
    StateType State;

    function _constructor_() el_constructor public
    {
        size = 0;
        State = StateType.Empty;
    }

    function push() public
    {
        size = size + 1;
        if (size > 50) {
            State = StateType.MoreThan50;
        } else {
            State = StateType.Normal;
        }
    }

    function pop() public
    {
        if (size == 0) {
            revert();
        }
        size = size - 1;
        if (size == 0) {
            State = StateType.Empty;
        } else if (size > 50) {
            State = StateType.MoreThan50;
        } else {
            State = StateType.Normal;
        }
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (MoreThan50) ---push--> (Empty)
		require(State == StateType.MoreThan50);
		push();
		assert(!(State == StateType.Empty));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (MoreThan50) ---push--> (Normal)
		require(State == StateType.MoreThan50);
		push();
		assert(!(State == StateType.Normal));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (MoreThan50) ---push--> (MoreThan50)
		require(State == StateType.MoreThan50);
		push();
		assert(!(State == StateType.MoreThan50));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (MoreThan50) ---pop--> (Empty)
		require(State == StateType.MoreThan50);
		pop();
		assert(!(State == StateType.Empty));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (MoreThan50) ---pop--> (Normal)
		require(State == StateType.MoreThan50);
		pop();
		assert(!(State == StateType.Normal));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (MoreThan50) ---pop--> (MoreThan50)
		require(State == StateType.MoreThan50);
		pop();
		assert(!(State == StateType.MoreThan50));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
