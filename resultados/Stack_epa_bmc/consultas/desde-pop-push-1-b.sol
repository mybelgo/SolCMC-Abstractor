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
		// (pop()-push()) ---push--> (pop()-push())
		require((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit)));
		push();
		assert(!((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (pop()-push()) ---push--> (pop())
		require((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit)));
		push();
		assert(!((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (!(((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (pop()-push()) ---pop--> (pop()-push())
		require((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit)));
		pop();
		assert(!((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (pop()-push()) ---pop--> (push())
		require((((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))) && (((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit)));
		pop();
		assert(!((((size < limit) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit))) && (size < limit)) && (!(((State != StateType.Empty) && (limit > 1 && (State == StateType.Empty) == (size == 0) && (State == StateType.Normal) == (size > 0 && size < limit) && (State == StateType.Full) == (size == limit)))))));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
