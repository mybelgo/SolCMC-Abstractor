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
		State = StateType.Requested;
		BankAgent = bankAgent;
	}
	
	
	function BeginReviewProcess() public {
		require(State == StateType.Requested);
		
		if (msg.sender != BankAgent) { revert(); }
		
		LockerStatus = "Pending";
		State = StateType.DocumentReview;
	}
	
	
	function RejectApplication(string memory rejectionReason) public {
		require(State == StateType.DocumentReview);
		
		if (msg.sender != BankAgent) { revert(); }
		
		RejectionReason = rejectionReason;
		LockerStatus = "Rejected";
		State = StateType.DocumentReview;
	}
	
	
	function UploadDocuments(string memory lockerIdentifier, string memory image) public {
		require(State == StateType.DocumentReview);
		
		if (msg.sender != BankAgent) { revert(); }
		
		LockerStatus = "Approved";
		Image = image;
		LockerIdentifier = lockerIdentifier;
		State = StateType.AvailableToShare;
	}
	
	
	function ShareWithThirdParty(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) public {
		require(State == StateType.AvailableToShare);
		
		if (msg.sender != Owner) { revert(); }
		
		ThirdPartyRequestor = thirdPartyRequestor;
		CurrentAuthorizedUser = ThirdPartyRequestor;
		LockerStatus = "Shared";
		IntendedPurpose = intendedPurpose;
		ExpirationDate = expirationDate;
		State = StateType.SharingWithThirdParty;
	}
	
	
	function AcceptSharingRequest() public {
		require(State == StateType.SharingRequestPending);
		
		if (msg.sender != Owner) { revert(); }
		
		CurrentAuthorizedUser = ThirdPartyRequestor;
		State = StateType.SharingWithThirdParty;
	}
	
	
	function RejectSharingRequest() public {
		require(State == StateType.SharingRequestPending);
		
		if (msg.sender != Owner) { revert(); }
		
		LockerStatus = "Available";
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		State = StateType.AvailableToShare;
	}

	function RequestLockerAccess(string memory intendedPurpose) public {
		require(State == StateType.AvailableToShare);
		
		if (msg.sender == Owner) { revert(); }
		
		ThirdPartyRequestor = msg.sender;
		IntendedPurpose = intendedPurpose;
		State = StateType.SharingRequestPending;
	}
	
	
	function ReleaseLockerAccess() public {
		require(State == StateType.SharingWithThirdParty);
		
		if (msg.sender != CurrentAuthorizedUser) { revert(); }
		
		LockerStatus = "Available";
		ThirdPartyRequestor = 0x0000000000000000000000000000000000000000;
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		IntendedPurpose = "";
		State = StateType.AvailableToShare;
	}
	
	
	function RevokeAccessFromThirdParty() public {
		require(State == StateType.SharingWithThirdParty);
		
		if (msg.sender != Owner) { revert(); }
		
		LockerStatus = "Available";
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		State = StateType.AvailableToShare;
	}

	function Terminate() public {
		require(State == StateType.AvailableToShare ||
		        State == StateType.SharingRequestPending ||
		        State == StateType.SharingWithThirdParty);
		
		if (msg.sender != BankAgent) { revert(); }
		
		CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
		State = StateType.Terminated;
	}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (BeginReviewProcess habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.Requested)));  // Consulta 0
	}

	function consulta_1(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (RejectApplication habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.DocumentReview)));  // Consulta 1
	}

	function consulta_2(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (UploadDocuments habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.DocumentReview)));  // Consulta 2
	}

	function consulta_3(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (ShareWithThirdParty habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.AvailableToShare)));  // Consulta 3
	}

	function consulta_4(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (AcceptSharingRequest habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.SharingRequestPending)));  // Consulta 4
	}

	function consulta_5(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (RejectSharingRequest habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.SharingRequestPending)));  // Consulta 5
	}

	function consulta_6(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (RequestLockerAccess habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.AvailableToShare)));  // Consulta 6
	}

	function consulta_7(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (ReleaseLockerAccess habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.SharingWithThirdParty)));  // Consulta 7
	}

	function consulta_8(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (RevokeAccessFromThirdParty habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.SharingWithThirdParty)));  // Consulta 8
	}

	function consulta_9(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication-UploadDocuments) ---UploadDocuments--> (Terminate habilitada)
		require(((State == StateType.DocumentReview)) && ((State == StateType.DocumentReview)) && (!((State == StateType.Requested))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.AvailableToShare))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty))));
		UploadDocuments(lockerIdentifier, image);
		assert(!((State == StateType.AvailableToShare || 		        State == StateType.SharingRequestPending || 		        State == StateType.SharingWithThirdParty)));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
