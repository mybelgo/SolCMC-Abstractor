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
		require(State == StateType.Respond);
		
		if (Requestor != msg.sender) { revert(); }
		
		RequestMessage = requestMessage;
		State = StateType.Request;
	}
	
	
	function SendResponse(string memory responseMessage) public {
		require(State == StateType.Request);
		
		Responder = msg.sender;
		ResponseMessage = responseMessage;
		State = StateType.Respond;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(string memory responseMessage) consulta public {
		// (Request) ---SendResponse--> (Request)
		require(State == StateType.Request);
		SendResponse(responseMessage);
		assert(!(State == StateType.Request));  // Consulta 0
	}

	function consulta_1(string memory responseMessage) consulta public {
		// (Request) ---SendResponse--> (Respond)
		require(State == StateType.Request);
		SendResponse(responseMessage);
		assert(!(State == StateType.Respond));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
