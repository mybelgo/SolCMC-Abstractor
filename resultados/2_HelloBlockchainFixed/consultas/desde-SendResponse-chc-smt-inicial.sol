contract HelloBlockchain {
	enum StateType { Request, Respond}
	StateType State;
	
	address public Requestor;
	address public Responder;

	string public RequestMessage;
	string public ResponseMessage;

	function _constructor_(string memory message) el_constructor  public {
		Requestor = msg.sender;
		RequestMessage = message;
		State = StateType.Request;
	}

	function SendRequest(string memory requestMessage) no_constructor  public {
		require(State == StateType.Respond);
		if (Requestor != msg.sender) { revert(); }
		RequestMessage = requestMessage;
		State = StateType.Request;
	}

	function SendResponse(string memory responseMessage) no_constructor  public {
		require(State == StateType.Request);
		Responder = msg.sender;
		ResponseMessage = responseMessage;
		State = StateType.Respond;
	}

	bool construido = false;
	modifier no_constructor { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0(string memory responseMessage) consulta public {
		// (SendResponse) ---SendResponse--> ()
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		SendResponse(responseMessage);
		assert(!((!((State == StateType.Respond))) && (!((State == StateType.Request)))));  // Consulta 0
	}

	function consulta_1(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendResponse) ---_tiempo_--> ()
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!((State == StateType.Respond))) && (!((State == StateType.Request)))));  // Consulta 1
	}

	function consulta_2(string memory responseMessage) consulta public {
		// (SendResponse) ---SendResponse--> (SendRequest)
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		SendResponse(responseMessage);
		assert(!(((State == StateType.Respond)) && (!((State == StateType.Request)))));  // Consulta 2
	}

	function consulta_3(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendResponse) ---_tiempo_--> (SendRequest)
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((State == StateType.Respond)) && (!((State == StateType.Request)))));  // Consulta 3
	}

	function consulta_4(string memory responseMessage) consulta public {
		// (SendResponse) ---SendResponse--> (SendResponse)
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		SendResponse(responseMessage);
		assert(!(((State == StateType.Request)) && (!((State == StateType.Respond)))));  // Consulta 4
	}

	function consulta_5(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendResponse) ---_tiempo_--> (SendResponse)
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((State == StateType.Request)) && (!((State == StateType.Respond)))));  // Consulta 5
	}

	function consulta_6(string memory responseMessage) consulta public {
		// (SendResponse) ---SendResponse--> (SendRequest,SendResponse)
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		SendResponse(responseMessage);
		assert(!(((State == StateType.Respond)) && ((State == StateType.Request))));  // Consulta 6
	}

	function consulta_7(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendResponse) ---_tiempo_--> (SendRequest,SendResponse)
		require(((State == StateType.Request)) && (!((State == StateType.Respond))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((State == StateType.Respond)) && ((State == StateType.Request))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
