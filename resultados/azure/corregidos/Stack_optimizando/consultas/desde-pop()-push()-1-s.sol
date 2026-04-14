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
		// (pop()-push()) ---push--> (pop()-push())
		require(((State != StateType.Empty)) && ((true)));
		push();
		assert(!(((State != StateType.Empty)) && ((true))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (pop()-push()) ---pop--> (pop()-push())
		require(((State != StateType.Empty)) && ((true)));
		pop();
		assert(!(((State != StateType.Empty)) && ((true))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (pop()-push()) ---pop--> (push())
		require(((State != StateType.Empty)) && ((true)));
		pop();
		assert(!(((true)) && (!((State != StateType.Empty)))));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
