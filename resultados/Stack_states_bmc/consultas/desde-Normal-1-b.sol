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
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (Normal) ---push--> (Empty)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		push();
		assert(!((State == StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Normal) ---push--> (Normal)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		push();
		assert(!((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (Normal) ---push--> (Full)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		push();
		assert(!((State == StateType.Full) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (Normal) ---push--> (complemento)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		push();
		assert(!(0 + (((State == StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))?1:0) + (((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))?1:0) + (((State == StateType.Full) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))?1:0) == 0));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Normal) ---pop--> (Empty)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		pop();
		assert(!((State == StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Normal) ---pop--> (Normal)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		pop();
		assert(!((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Normal) ---pop--> (Full)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		pop();
		assert(!((State == StateType.Full) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Normal) ---pop--> (complemento)
		require((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)));
		pop();
		assert(!(0 + (((State == StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))?1:0) + (((State == StateType.Normal) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))?1:0) + (((State == StateType.Full) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))?1:0) == 0));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
