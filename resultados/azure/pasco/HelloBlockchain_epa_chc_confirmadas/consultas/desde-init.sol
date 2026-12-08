contract HelloBlockchain {
     //Set of States
    enum StateType { Request, Respond}

    //List of properties
    StateType State;
    address Requestor;
    address Responder;

    uint RequestMessageCode;
    uint ResponseMessageCode;

    // constructor function
    function _constructor_(uint messageCode) el_constructor public
    {
        Requestor = msg.sender;
        RequestMessageCode = messageCode;
        State = StateType.Respond;
    }

    // call this function to send a request
    function SendRequest(uint requestMessageCode) fue_construido  public
    {
        if (Requestor != msg.sender)
        {
            revert();
        }

        // FIX: Add precondition
        if (State != StateType.Respond)
        {
            revert();
        }

        RequestMessageCode = requestMessageCode;
        State = StateType.Request;
    }

    // call this function to send a response
    function SendResponse(uint responseMessageCode) fue_construido  public
    {
        // FIX: Add precondition
        if (State != StateType.Request)
        {
            revert();
        }

       //Verification.Assert(State == StateType.Request);

        Responder = msg.sender;

        // call ContractUpdated() to record this action
        ResponseMessageCode = responseMessageCode;
        State = StateType.Respond;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(uint messageCode) consulta public {
		// (init) ---_constructor_--> (SendRequest(requestMessageCode)-SendResponse(responseMessageCode))
		require(!construido);
		_constructor_(messageCode);
		assert(!((((State == StateType.Respond))) && (((State == StateType.Request)))));  // Consulta 0
	}

	function consulta_1(uint messageCode) consulta public {
		// (init) ---_constructor_--> (SendResponse(responseMessageCode))
		require(!construido);
		_constructor_(messageCode);
		assert(!((((State == StateType.Request))) && (!(((State == StateType.Respond))))));  // Consulta 1
	}

	function consulta_2(uint messageCode) consulta public {
		// (init) ---_constructor_--> (SendRequest(requestMessageCode))
		require(!construido);
		_constructor_(messageCode);
		assert(!((((State == StateType.Respond))) && (!(((State == StateType.Request))))));  // Consulta 2
	}

	function consulta_3(uint messageCode) consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_(messageCode);
		assert(!((!(((State == StateType.Respond)))) && (!(((State == StateType.Request))))));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
