// https://github.com/j-godoy/PASCo/blob/main/Contracts/DigitalLocker_fixed.sol

contract DigitalLocker {
    enum StateType { Requested, DocumentReview, AvailableToShare, SharingRequestPending, SharingWithThirdParty, Terminated }
    address Owner;
    address BankAgent;
    uint LockerIdentifier;
    address CurrentAuthorizedUser;
    uint ExpirationTimestamp;
    uint ImageCode;
    address ThirdPartyRequestor;
    bool HasIntendedPurpose;
    enum LockerStatusEnum {Pending, Rejected, Approved, Shared, Available}
    LockerStatusEnum LockerStatus;
    uint RejectionReasonCode;
    StateType State;

    function _constructor_(address bankAgent) el_constructor public
    {
        Owner = msg.sender;

        State = StateType.Requested;

        BankAgent = bankAgent;
    }

    function BeginReviewProcess() fue_construido  public
    {
        /* Need to update, likely with registry to confirm sender is agent
        Also need to add a function to re-assign the agent.
        */
        if (Owner == msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.Requested);

        BankAgent = msg.sender;

        LockerStatus = LockerStatusEnum.Pending;
        State = StateType.DocumentReview;
    }

    function RejectApplication(uint rejectionReason) fue_construido  internal
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }

        RejectionReasonCode = rejectionReason;
        LockerStatus = LockerStatusEnum.Rejected;
        State = StateType.DocumentReview;
    }

    function UploadDocuments(uint lockerIdentifier, uint imageCode) fue_construido  public
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.DocumentReview);


        LockerStatus = LockerStatusEnum.Approved;
        ImageCode = imageCode;
        LockerIdentifier = lockerIdentifier;
        State = StateType.AvailableToShare;
    }

    function ShareWithThirdParty(address thirdPartyRequestor, uint expirationTimestamp) fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.AvailableToShare);

        ThirdPartyRequestor = thirdPartyRequestor;
        CurrentAuthorizedUser = ThirdPartyRequestor;

        LockerStatus = LockerStatusEnum.Shared;
        HasIntendedPurpose = true;
        ExpirationTimestamp = expirationTimestamp;
        State = StateType.SharingWithThirdParty;
    }

    function AcceptSharingRequest() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingRequestPending);

        CurrentAuthorizedUser = ThirdPartyRequestor;
        State = StateType.SharingWithThirdParty;
    }

    function RejectSharingRequest() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingRequestPending);

        LockerStatus = LockerStatusEnum.Available;
        CurrentAuthorizedUser = address(0);
        State = StateType.AvailableToShare;
    }

    function RequestLockerAccess() fue_construido  public
    {
        if (Owner == msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.AvailableToShare);

        ThirdPartyRequestor = msg.sender;
        HasIntendedPurpose = true;
        State = StateType.SharingRequestPending;
    }

    function ReleaseLockerAccess() fue_construido  public
    {

        if (CurrentAuthorizedUser != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingWithThirdParty);

        LockerStatus = LockerStatusEnum.Available;
        ThirdPartyRequestor = address(0);
        CurrentAuthorizedUser = address(0);
        HasIntendedPurpose = false;
        State = StateType.AvailableToShare;
    }
    
    function RevokeAccessFromThirdParty() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingWithThirdParty);

        LockerStatus = LockerStatusEnum.Available;
        CurrentAuthorizedUser = address(0);
        State = StateType.AvailableToShare;
    }

    function Terminate() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State != StateType.Requested &&
                State != StateType.DocumentReview &&
                State != StateType.Terminated);

        CurrentAuthorizedUser = address(0);
        State = StateType.Terminated;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public {
		// (SharingRequestPending) ---BeginReviewProcess--> (Requested)
		require(State == StateType.SharingRequestPending);
		BeginReviewProcess();
		assert(!(State == StateType.Requested));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (SharingRequestPending) ---BeginReviewProcess--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		BeginReviewProcess();
		assert(!(State == StateType.DocumentReview));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (SharingRequestPending) ---BeginReviewProcess--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		BeginReviewProcess();
		assert(!(State == StateType.AvailableToShare));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (SharingRequestPending) ---BeginReviewProcess--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		BeginReviewProcess();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (SharingRequestPending) ---BeginReviewProcess--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		BeginReviewProcess();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (SharingRequestPending) ---BeginReviewProcess--> (Terminated)
		require(State == StateType.SharingRequestPending);
		BeginReviewProcess();
		assert(!(State == StateType.Terminated));  // Consulta 5
	}

	function consulta_6(uint lockerIdentifier, uint imageCode) consulta public {
		// (SharingRequestPending) ---UploadDocuments--> (Requested)
		require(State == StateType.SharingRequestPending);
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!(State == StateType.Requested));  // Consulta 6
	}

	function consulta_7(uint lockerIdentifier, uint imageCode) consulta public {
		// (SharingRequestPending) ---UploadDocuments--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!(State == StateType.DocumentReview));  // Consulta 7
	}

	function consulta_8(uint lockerIdentifier, uint imageCode) consulta public {
		// (SharingRequestPending) ---UploadDocuments--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!(State == StateType.AvailableToShare));  // Consulta 8
	}

	function consulta_9(uint lockerIdentifier, uint imageCode) consulta public {
		// (SharingRequestPending) ---UploadDocuments--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!(State == StateType.SharingRequestPending));  // Consulta 9
	}

	function consulta_10(uint lockerIdentifier, uint imageCode) consulta public {
		// (SharingRequestPending) ---UploadDocuments--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 10
	}

	function consulta_11(uint lockerIdentifier, uint imageCode) consulta public {
		// (SharingRequestPending) ---UploadDocuments--> (Terminated)
		require(State == StateType.SharingRequestPending);
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!(State == StateType.Terminated));  // Consulta 11
	}

	function consulta_12(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (SharingRequestPending) ---ShareWithThirdParty--> (Requested)
		require(State == StateType.SharingRequestPending);
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!(State == StateType.Requested));  // Consulta 12
	}

	function consulta_13(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (SharingRequestPending) ---ShareWithThirdParty--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!(State == StateType.DocumentReview));  // Consulta 13
	}

	function consulta_14(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (SharingRequestPending) ---ShareWithThirdParty--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!(State == StateType.AvailableToShare));  // Consulta 14
	}

	function consulta_15(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (SharingRequestPending) ---ShareWithThirdParty--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!(State == StateType.SharingRequestPending));  // Consulta 15
	}

	function consulta_16(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (SharingRequestPending) ---ShareWithThirdParty--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 16
	}

	function consulta_17(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (SharingRequestPending) ---ShareWithThirdParty--> (Terminated)
		require(State == StateType.SharingRequestPending);
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!(State == StateType.Terminated));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (Requested)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.Requested));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.DocumentReview));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.AvailableToShare));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (Terminated)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.Terminated));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (Requested)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.Requested));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.DocumentReview));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.AvailableToShare));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (Terminated)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.Terminated));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (SharingRequestPending) ---RequestLockerAccess--> (Requested)
		require(State == StateType.SharingRequestPending);
		RequestLockerAccess();
		assert(!(State == StateType.Requested));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (SharingRequestPending) ---RequestLockerAccess--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		RequestLockerAccess();
		assert(!(State == StateType.DocumentReview));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (SharingRequestPending) ---RequestLockerAccess--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		RequestLockerAccess();
		assert(!(State == StateType.AvailableToShare));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (SharingRequestPending) ---RequestLockerAccess--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		RequestLockerAccess();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (SharingRequestPending) ---RequestLockerAccess--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		RequestLockerAccess();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (SharingRequestPending) ---RequestLockerAccess--> (Terminated)
		require(State == StateType.SharingRequestPending);
		RequestLockerAccess();
		assert(!(State == StateType.Terminated));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (SharingRequestPending) ---ReleaseLockerAccess--> (Requested)
		require(State == StateType.SharingRequestPending);
		ReleaseLockerAccess();
		assert(!(State == StateType.Requested));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (SharingRequestPending) ---ReleaseLockerAccess--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		ReleaseLockerAccess();
		assert(!(State == StateType.DocumentReview));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (SharingRequestPending) ---ReleaseLockerAccess--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		ReleaseLockerAccess();
		assert(!(State == StateType.AvailableToShare));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (SharingRequestPending) ---ReleaseLockerAccess--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		ReleaseLockerAccess();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (SharingRequestPending) ---ReleaseLockerAccess--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		ReleaseLockerAccess();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (SharingRequestPending) ---ReleaseLockerAccess--> (Terminated)
		require(State == StateType.SharingRequestPending);
		ReleaseLockerAccess();
		assert(!(State == StateType.Terminated));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (SharingRequestPending) ---RevokeAccessFromThirdParty--> (Requested)
		require(State == StateType.SharingRequestPending);
		RevokeAccessFromThirdParty();
		assert(!(State == StateType.Requested));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (SharingRequestPending) ---RevokeAccessFromThirdParty--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		RevokeAccessFromThirdParty();
		assert(!(State == StateType.DocumentReview));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (SharingRequestPending) ---RevokeAccessFromThirdParty--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		RevokeAccessFromThirdParty();
		assert(!(State == StateType.AvailableToShare));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (SharingRequestPending) ---RevokeAccessFromThirdParty--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		RevokeAccessFromThirdParty();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (SharingRequestPending) ---RevokeAccessFromThirdParty--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		RevokeAccessFromThirdParty();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (SharingRequestPending) ---RevokeAccessFromThirdParty--> (Terminated)
		require(State == StateType.SharingRequestPending);
		RevokeAccessFromThirdParty();
		assert(!(State == StateType.Terminated));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (SharingRequestPending) ---Terminate--> (Requested)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.Requested));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (SharingRequestPending) ---Terminate--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.DocumentReview));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (SharingRequestPending) ---Terminate--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.AvailableToShare));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (SharingRequestPending) ---Terminate--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (SharingRequestPending) ---Terminate--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (SharingRequestPending) ---Terminate--> (Terminated)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 53
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
