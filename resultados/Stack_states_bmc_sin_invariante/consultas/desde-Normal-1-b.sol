contract Stack {
    enum StateType { Empty, Normal, Full }

    uint size;
    uint limit;
    StateType State;

    function _constructor_(uint _limit) el_constructor public
    {
        require(_limit > 1);
        limit = _limit;
        size = 0;
        State = StateType.Empty;
    }

    function push() fue_construido  public
    {
        require(size < limit);
        size = size + 1;
        if (size == limit) {
            State = StateType.Full;
        } else {
            State = StateType.Normal;
        }
    }

    function pop() fue_construido  public
    {
        if (size == 0) {
            revert();
        }
        size = size - 1;
        if (size == 0) {
            State = StateType.Empty;
        } else {
            State = StateType.Normal;
        }

    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete size; delete limit; delete State; _; }

	function consulta_0() consulta public {
		// (Normal) ---push--> (Empty)
		require(State == StateType.Normal);
		push();
		assert(!(State == StateType.Empty));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Normal) ---push--> (Normal)
		require(State == StateType.Normal);
		push();
		assert(!(State == StateType.Normal));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (Normal) ---push--> (Full)
		require(State == StateType.Normal);
		push();
		assert(!(State == StateType.Full));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Normal) ---pop--> (Empty)
		require(State == StateType.Normal);
		pop();
		assert(!(State == StateType.Empty));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Normal) ---pop--> (Normal)
		require(State == StateType.Normal);
		pop();
		assert(!(State == StateType.Normal));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Normal) ---pop--> (Full)
		require(State == StateType.Normal);
		pop();
		assert(!(State == StateType.Full));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
