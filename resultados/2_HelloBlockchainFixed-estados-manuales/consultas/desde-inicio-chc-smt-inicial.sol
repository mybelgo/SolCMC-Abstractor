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

	function consulta_0(string memory message) consulta public {
		// (inicio) ---_constructor_--> (Request)
		require(!construido);
		_constructor_(message);
		assert(!(State == StateType.Request));  // Consulta 0
	}

	function consulta_1(string memory message) consulta public {
		// (inicio) ---_constructor_--> (Respond)
		require(!construido);
		_constructor_(message);
		assert(!(State == StateType.Respond));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
