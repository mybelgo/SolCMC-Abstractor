contract DigitalLocker {
	enum StateType {Requested, DocumentReview, AvailableToShare, SharingRequestPending, SharingWithThirdParty, Terminated}
	address public Owner;
	address public BankAgent;
	string public LockerFriendlyName;
	string public LockerIdentifier;
	address public CurrentAuthorizedUser;
	string public ExpirationDate;
	string public Image;
	address public ThirdPartyRequestor;
	string public IntendedPurpose;
	string public LockerStatus;
	string public RejectionReason;
	StateType public State;
	
	
	function _constructor_(string memory lockerFriendlyName, address bankAgent) el_constructor public {
		Owner = msg.sender;
		LockerFriendlyName = lockerFriendlyName;
		State = StateType.DocumentReview;
		BankAgent = bankAgent;
	}
	
	
	function BeginReviewProcess() public {
		if (msg.sender == Owner) { revert(); }
		
		BankAgent = msg.sender;
		LockerStatus = "Pending";
		State = StateType.DocumentReview;
	}
	
	
	function RejectApplication(string memory rejectionReason) public {
		if (msg.sender != BankAgent) { revert(); }
		
		RejectionReason = rejectionReason;
		LockerStatus = "Rejected";
		State = StateType.DocumentReview;
	}
	
	
	function UploadDocuments(string memory lockerIdentifier, string memory image) public {
		if (msg.sender != BankAgent) { revert(); }
		
		LockerStatus = "Approved";
		Image = image;
		LockerIdentifier = lockerIdentifier;
		State = StateType.AvailableToShare;
	}
	
	
	function ShareWithThirdParty(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) public {
		if (msg.sender != Owner) { revert(); }
		
		ThirdPartyRequestor = thirdPartyRequestor;
		CurrentAuthorizedUser = ThirdPartyRequestor;
		LockerStatus = "Shared";
		IntendedPurpose = intendedPurpose;
		ExpirationDate = expirationDate;
		State = StateType.SharingWithThirdParty;
	}
	
	
	function AcceptSharingRequest() public {
		if (msg.sender != Owner) { revert(); }
		
		CurrentAuthorizedUser = ThirdPartyRequestor;
		State = StateType.SharingWithThirdParty;
	}
	
	
	function RejectSharingRequest() public {
		if (msg.sender != Owner) { revert(); }
		
		LockerStatus = "Available";
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		State = StateType.AvailableToShare;
	}

	function RequestLockerAccess(string memory intendedPurpose) public {
		if (msg.sender == Owner) { revert(); }
		
		ThirdPartyRequestor = msg.sender;
		IntendedPurpose = intendedPurpose;
		State = StateType.SharingRequestPending;
	}
	
	
	function ReleaseLockerAccess() public {
		if (msg.sender != CurrentAuthorizedUser) { revert(); }
		
		LockerStatus = "Available";
		ThirdPartyRequestor = 0x0000000000000000000000000000000000000000;
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		IntendedPurpose = "";
		State = StateType.AvailableToShare;
	}
	
	
	function RevokeAccessFromThirdParty() public {
		if (msg.sender != Owner) { revert(); }
		
		LockerStatus = "Available";
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		State = StateType.AvailableToShare;
	}

	function Terminate() public {
		if (msg.sender != Owner) { revert(); }
		
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		State = StateType.Terminated;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(string memory lockerFriendlyName, address bankAgent) consulta public {
		// (inicio) ---_constructor_--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require(!construido);
		_constructor_(lockerFriendlyName, bankAgent);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 0
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
