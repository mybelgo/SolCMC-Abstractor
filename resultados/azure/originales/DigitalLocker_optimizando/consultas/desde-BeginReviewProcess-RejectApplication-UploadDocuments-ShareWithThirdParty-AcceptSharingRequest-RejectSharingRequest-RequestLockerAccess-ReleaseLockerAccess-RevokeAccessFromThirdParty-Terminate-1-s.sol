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

	function consulta_0() consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---BeginReviewProcess--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		BeginReviewProcess();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 0
	}

	function consulta_1(string memory rejectionReason) consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---RejectApplication--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		RejectApplication(rejectionReason);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 1
	}

	function consulta_2(string memory lockerIdentifier, string memory image) consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---UploadDocuments--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		UploadDocuments(lockerIdentifier, image);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 2
	}

	function consulta_3(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---ShareWithThirdParty--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---AcceptSharingRequest--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		AcceptSharingRequest();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---RejectSharingRequest--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		RejectSharingRequest();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 5
	}

	function consulta_6(string memory intendedPurpose) consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---RequestLockerAccess--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		RequestLockerAccess(intendedPurpose);
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---ReleaseLockerAccess--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		ReleaseLockerAccess();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---RevokeAccessFromThirdParty--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		RevokeAccessFromThirdParty();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate) ---Terminate--> (BeginReviewProcess-RejectApplication-UploadDocuments-ShareWithThirdParty-AcceptSharingRequest-RejectSharingRequest-RequestLockerAccess-ReleaseLockerAccess-RevokeAccessFromThirdParty-Terminate)
		require((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true));
		Terminate();
		assert(!((true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true) && (true || true)));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
