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

	function consulta_0(uint requestMessageCode) consulta public {
		// (Request) ---SendRequest--> (Request)
		require(State == StateType.Request);
		SendRequest(requestMessageCode);
		assert(!(State == StateType.Request));  // Consulta 0
	}

	function consulta_1(uint requestMessageCode) consulta public {
		// (Request) ---SendRequest--> (Respond)
		require(State == StateType.Request);
		SendRequest(requestMessageCode);
		assert(!(State == StateType.Respond));  // Consulta 1
	}

	function consulta_2(uint requestMessageCode) consulta public {
		// (Request) ---SendRequest--> (complemento)
		require(State == StateType.Request);
		SendRequest(requestMessageCode);
		assert(!(0 + ((State == StateType.Request)?1:0) + ((State == StateType.Respond)?1:0) == 0));  // Consulta 2
	}

	function consulta_3(uint responseMessageCode) consulta public {
		// (Request) ---SendResponse--> (Request)
		require(State == StateType.Request);
		SendResponse(responseMessageCode);
		assert(!(State == StateType.Request));  // Consulta 3
	}

	function consulta_4(uint responseMessageCode) consulta public {
		// (Request) ---SendResponse--> (Respond)
		require(State == StateType.Request);
		SendResponse(responseMessageCode);
		assert(!(State == StateType.Respond));  // Consulta 4
	}

	function consulta_5(uint responseMessageCode) consulta public {
		// (Request) ---SendResponse--> (complemento)
		require(State == StateType.Request);
		SendResponse(responseMessageCode);
		assert(!(0 + ((State == StateType.Request)?1:0) + ((State == StateType.Respond)?1:0) == 0));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
