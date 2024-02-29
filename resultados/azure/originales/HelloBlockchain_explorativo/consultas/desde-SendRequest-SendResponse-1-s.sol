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
		// (SendRequest-SendResponse) ---SendRequest--> (SendRequest-SendResponse)
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((true || true) && (true || true)));  // Consulta 0
	}

	function consulta_1(string memory requestMessage) consulta public {
		// (SendRequest-SendResponse) ---SendRequest--> (SendResponse)
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 1
	}

	function consulta_2(string memory requestMessage) consulta public {
		// (SendRequest-SendResponse) ---SendRequest--> (SendRequest)
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 2
	}

	function consulta_3(string memory requestMessage) consulta public {
		// (SendRequest-SendResponse) ---SendRequest--> ()
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 3
	}

	function consulta_4(string memory responseMessage) consulta public {
		// (SendRequest-SendResponse) ---SendResponse--> (SendRequest-SendResponse)
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((true || true) && (true || true)));  // Consulta 4
	}

	function consulta_5(string memory responseMessage) consulta public {
		// (SendRequest-SendResponse) ---SendResponse--> (SendResponse)
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 5
	}

	function consulta_6(string memory responseMessage) consulta public {
		// (SendRequest-SendResponse) ---SendResponse--> (SendRequest)
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 6
	}

	function consulta_7(string memory responseMessage) consulta public {
		// (SendRequest-SendResponse) ---SendResponse--> ()
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
