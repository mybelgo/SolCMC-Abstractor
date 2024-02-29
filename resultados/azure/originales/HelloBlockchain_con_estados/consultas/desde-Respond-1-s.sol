contract HelloBlockchain {
	enum StateType {Request, Respond}
	
	StateType public State;
	address public Requestor;
	address public Responder;
	
	string public RequestMessage;
	string public ResponseMessage;
	
	
	function _constructor_(string memory message) el_constructor public {
		Requestor = msg.sender;
		RequestMessage = message;
		State = StateType.Request;
	}
	
	
	function SendRequest(string memory requestMessage) public {
		if (Requestor != msg.sender) { revert(); }
		
		RequestMessage = requestMessage;
		State = StateType.Request;
	}
	
	
	function SendResponse(string memory responseMessage) public {
		Responder = msg.sender;
		ResponseMessage = responseMessage;
		State = StateType.Respond;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(string memory requestMessage) consulta public {
		// (Respond) ---SendRequest--> (Request)
		require(State == StateType.Respond);
		SendRequest(requestMessage);
		assert(!(State == StateType.Request));  // Consulta 0
	}

	function consulta_1(string memory requestMessage) consulta public {
		// (Respond) ---SendRequest--> (Respond)
		require(State == StateType.Respond);
		SendRequest(requestMessage);
		assert(!(State == StateType.Respond));  // Consulta 1
	}

	function consulta_2(string memory responseMessage) consulta public {
		// (Respond) ---SendResponse--> (Request)
		require(State == StateType.Respond);
		SendResponse(responseMessage);
		assert(!(State == StateType.Request));  // Consulta 2
	}

	function consulta_3(string memory responseMessage) consulta public {
		// (Respond) ---SendResponse--> (Respond)
		require(State == StateType.Respond);
		SendResponse(responseMessage);
		assert(!(State == StateType.Respond));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
