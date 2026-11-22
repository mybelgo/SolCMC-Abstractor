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
		// (pop()-push()) ---push--> (pop()-push())
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		push();
		assert(!((((State != StateType.Empty))) && (((size < limit)) && (size < limit))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (pop()-push()) ---push--> (pop())
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		push();
		assert(!((((State != StateType.Empty))) && (!(((size < limit)) && (size < limit)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (pop()-push()) ---push--> (push())
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		push();
		assert(!((((size < limit)) && (size < limit)) && (!(((State != StateType.Empty))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (pop()-push()) ---push--> ()
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		push();
		assert(!((!(((State != StateType.Empty)))) && (!(((size < limit)) && (size < limit)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (pop()-push()) ---pop--> (pop()-push())
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		pop();
		assert(!((((State != StateType.Empty))) && (((size < limit)) && (size < limit))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (pop()-push()) ---pop--> (pop())
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		pop();
		assert(!((((State != StateType.Empty))) && (!(((size < limit)) && (size < limit)))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (pop()-push()) ---pop--> (push())
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		pop();
		assert(!((((size < limit)) && (size < limit)) && (!(((State != StateType.Empty))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (pop()-push()) ---pop--> ()
		require((((State != StateType.Empty))) && (((size < limit)) && (size < limit)));
		pop();
		assert(!((!(((State != StateType.Empty)))) && (!(((size < limit)) && (size < limit)))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
