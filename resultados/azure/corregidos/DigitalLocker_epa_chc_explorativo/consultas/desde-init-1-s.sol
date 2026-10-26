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

	function consulta_0(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview)))));  // Consulta 0
	}

	function consulta_1(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested))))));  // Consulta 1
	}

	function consulta_2(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.DocumentReview))))));  // Consulta 2
	}

	function consulta_3(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 3
	}

	function consulta_4(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 4
	}

	function consulta_5(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 5
	}

	function consulta_6(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 6
	}

	function consulta_7(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 7
	}

	function consulta_8(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 8
	}

	function consulta_9(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 9
	}

	function consulta_10(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 10
	}

	function consulta_11(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 11
	}

	function consulta_12(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested))))));  // Consulta 12
	}

	function consulta_13(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 13
	}

	function consulta_14(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 14
	}

	function consulta_15(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 15
	}

	function consulta_16(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 16
	}

	function consulta_17(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 17
	}

	function consulta_18(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 18
	}

	function consulta_19(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 19
	}

	function consulta_20(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 20
	}

	function consulta_21(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 21
	}

	function consulta_22(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 22
	}

	function consulta_23(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 23
	}

	function consulta_24(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 24
	}

	function consulta_25(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 25
	}

	function consulta_26(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 26
	}

	function consulta_27(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 27
	}

	function consulta_28(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 28
	}

	function consulta_29(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 29
	}

	function consulta_30(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 30
	}

	function consulta_31(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 31
	}

	function consulta_32(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 32
	}

	function consulta_33(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 33
	}

	function consulta_34(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 34
	}

	function consulta_35(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 35
	}

	function consulta_36(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 36
	}

	function consulta_37(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 37
	}

	function consulta_38(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 38
	}

	function consulta_39(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 39
	}

	function consulta_40(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 40
	}

	function consulta_41(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 41
	}

	function consulta_42(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 42
	}

	function consulta_43(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 43
	}

	function consulta_44(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 44
	}

	function consulta_45(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 45
	}

	function consulta_46(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 46
	}

	function consulta_47(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 47
	}

	function consulta_48(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 48
	}

	function consulta_49(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 49
	}

	function consulta_50(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 50
	}

	function consulta_51(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 51
	}

	function consulta_52(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 52
	}

	function consulta_53(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 53
	}

	function consulta_54(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 54
	}

	function consulta_55(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 55
	}

	function consulta_56(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 56
	}

	function consulta_57(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 57
	}

	function consulta_58(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 58
	}

	function consulta_59(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 59
	}

	function consulta_60(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 60
	}

	function consulta_61(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 61
	}

	function consulta_62(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 62
	}

	function consulta_63(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 63
	}

	function consulta_64(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 64
	}

	function consulta_65(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 65
	}

	function consulta_66(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 66
	}

	function consulta_67(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 67
	}

	function consulta_68(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 68
	}

	function consulta_69(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 69
	}

	function consulta_70(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 70
	}

	function consulta_71(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 71
	}

	function consulta_72(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 72
	}

	function consulta_73(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 73
	}

	function consulta_74(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 74
	}

	function consulta_75(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 75
	}

	function consulta_76(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 76
	}

	function consulta_77(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 77
	}

	function consulta_78(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 78
	}

	function consulta_79(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 79
	}

	function consulta_80(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 80
	}

	function consulta_81(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 81
	}

	function consulta_82(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 82
	}

	function consulta_83(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 83
	}

	function consulta_84(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 84
	}

	function consulta_85(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 85
	}

	function consulta_86(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 86
	}

	function consulta_87(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 87
	}

	function consulta_88(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 88
	}

	function consulta_89(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 89
	}

	function consulta_90(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 90
	}

	function consulta_91(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 91
	}

	function consulta_92(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 92
	}

	function consulta_93(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 93
	}

	function consulta_94(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 94
	}

	function consulta_95(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 95
	}

	function consulta_96(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 96
	}

	function consulta_97(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 97
	}

	function consulta_98(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 98
	}

	function consulta_99(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 99
	}

	function consulta_100(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 100
	}

	function consulta_101(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 101
	}

	function consulta_102(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 102
	}

	function consulta_103(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 103
	}

	function consulta_104(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 104
	}

	function consulta_105(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 105
	}

	function consulta_106(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 106
	}

	function consulta_107(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 107
	}

	function consulta_108(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 108
	}

	function consulta_109(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 109
	}

	function consulta_110(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 110
	}

	function consulta_111(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 111
	}

	function consulta_112(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 112
	}

	function consulta_113(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 113
	}

	function consulta_114(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 114
	}

	function consulta_115(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 115
	}

	function consulta_116(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 116
	}

	function consulta_117(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 117
	}

	function consulta_118(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 118
	}

	function consulta_119(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 119
	}

	function consulta_120(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 120
	}

	function consulta_121(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 121
	}

	function consulta_122(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 122
	}

	function consulta_123(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 123
	}

	function consulta_124(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 124
	}

	function consulta_125(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 125
	}

	function consulta_126(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 126
	}

	function consulta_127(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 127
	}

	function consulta_128(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 128
	}

	function consulta_129(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 129
	}

	function consulta_130(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 130
	}

	function consulta_131(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 131
	}

	function consulta_132(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 132
	}

	function consulta_133(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 133
	}

	function consulta_134(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 134
	}

	function consulta_135(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 135
	}

	function consulta_136(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 136
	}

	function consulta_137(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 137
	}

	function consulta_138(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 138
	}

	function consulta_139(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 139
	}

	function consulta_140(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 140
	}

	function consulta_141(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 141
	}

	function consulta_142(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 142
	}

	function consulta_143(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 143
	}

	function consulta_144(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 144
	}

	function consulta_145(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 145
	}

	function consulta_146(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 146
	}

	function consulta_147(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 147
	}

	function consulta_148(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 148
	}

	function consulta_149(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 149
	}

	function consulta_150(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 150
	}

	function consulta_151(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 151
	}

	function consulta_152(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 152
	}

	function consulta_153(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 153
	}

	function consulta_154(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 154
	}

	function consulta_155(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 155
	}

	function consulta_156(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 156
	}

	function consulta_157(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 157
	}

	function consulta_158(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 158
	}

	function consulta_159(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 159
	}

	function consulta_160(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 160
	}

	function consulta_161(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 161
	}

	function consulta_162(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 162
	}

	function consulta_163(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 163
	}

	function consulta_164(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 164
	}

	function consulta_165(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 165
	}

	function consulta_166(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 166
	}

	function consulta_167(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 167
	}

	function consulta_168(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 168
	}

	function consulta_169(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 169
	}

	function consulta_170(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 170
	}

	function consulta_171(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 171
	}

	function consulta_172(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 172
	}

	function consulta_173(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 173
	}

	function consulta_174(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 174
	}

	function consulta_175(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 175
	}

	function consulta_176(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 176
	}

	function consulta_177(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 177
	}

	function consulta_178(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 178
	}

	function consulta_179(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 179
	}

	function consulta_180(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 180
	}

	function consulta_181(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 181
	}

	function consulta_182(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 182
	}

	function consulta_183(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 183
	}

	function consulta_184(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 184
	}

	function consulta_185(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 185
	}

	function consulta_186(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 186
	}

	function consulta_187(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 187
	}

	function consulta_188(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 188
	}

	function consulta_189(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 189
	}

	function consulta_190(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 190
	}

	function consulta_191(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 191
	}

	function consulta_192(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 192
	}

	function consulta_193(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 193
	}

	function consulta_194(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 194
	}

	function consulta_195(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 195
	}

	function consulta_196(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 196
	}

	function consulta_197(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 197
	}

	function consulta_198(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 198
	}

	function consulta_199(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 199
	}

	function consulta_200(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 200
	}

	function consulta_201(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 201
	}

	function consulta_202(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 202
	}

	function consulta_203(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 203
	}

	function consulta_204(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 204
	}

	function consulta_205(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 205
	}

	function consulta_206(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 206
	}

	function consulta_207(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 207
	}

	function consulta_208(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 208
	}

	function consulta_209(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 209
	}

	function consulta_210(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 210
	}

	function consulta_211(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 211
	}

	function consulta_212(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 212
	}

	function consulta_213(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 213
	}

	function consulta_214(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 214
	}

	function consulta_215(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 215
	}

	function consulta_216(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 216
	}

	function consulta_217(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 217
	}

	function consulta_218(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 218
	}

	function consulta_219(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 219
	}

	function consulta_220(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 220
	}

	function consulta_221(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 221
	}

	function consulta_222(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 222
	}

	function consulta_223(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 223
	}

	function consulta_224(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 224
	}

	function consulta_225(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 225
	}

	function consulta_226(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 226
	}

	function consulta_227(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 227
	}

	function consulta_228(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 228
	}

	function consulta_229(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 229
	}

	function consulta_230(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 230
	}

	function consulta_231(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 231
	}

	function consulta_232(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 232
	}

	function consulta_233(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 233
	}

	function consulta_234(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 234
	}

	function consulta_235(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 235
	}

	function consulta_236(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 236
	}

	function consulta_237(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 237
	}

	function consulta_238(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 238
	}

	function consulta_239(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 239
	}

	function consulta_240(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 240
	}

	function consulta_241(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 241
	}

	function consulta_242(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 242
	}

	function consulta_243(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 243
	}

	function consulta_244(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 244
	}

	function consulta_245(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 245
	}

	function consulta_246(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 246
	}

	function consulta_247(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 247
	}

	function consulta_248(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 248
	}

	function consulta_249(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 249
	}

	function consulta_250(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 250
	}

	function consulta_251(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 251
	}

	function consulta_252(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 252
	}

	function consulta_253(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 253
	}

	function consulta_254(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 254
	}

	function consulta_255(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 255
	}

	function consulta_256(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 256
	}

	function consulta_257(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 257
	}

	function consulta_258(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 258
	}

	function consulta_259(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 259
	}

	function consulta_260(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 260
	}

	function consulta_261(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 261
	}

	function consulta_262(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 262
	}

	function consulta_263(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 263
	}

	function consulta_264(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 264
	}

	function consulta_265(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 265
	}

	function consulta_266(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 266
	}

	function consulta_267(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 267
	}

	function consulta_268(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 268
	}

	function consulta_269(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 269
	}

	function consulta_270(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 270
	}

	function consulta_271(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 271
	}

	function consulta_272(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 272
	}

	function consulta_273(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 273
	}

	function consulta_274(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 274
	}

	function consulta_275(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 275
	}

	function consulta_276(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 276
	}

	function consulta_277(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 277
	}

	function consulta_278(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 278
	}

	function consulta_279(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 279
	}

	function consulta_280(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 280
	}

	function consulta_281(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 281
	}

	function consulta_282(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 282
	}

	function consulta_283(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 283
	}

	function consulta_284(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 284
	}

	function consulta_285(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 285
	}

	function consulta_286(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 286
	}

	function consulta_287(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 287
	}

	function consulta_288(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 288
	}

	function consulta_289(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 289
	}

	function consulta_290(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 290
	}

	function consulta_291(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 291
	}

	function consulta_292(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 292
	}

	function consulta_293(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 293
	}

	function consulta_294(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 294
	}

	function consulta_295(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 295
	}

	function consulta_296(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 296
	}

	function consulta_297(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 297
	}

	function consulta_298(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 298
	}

	function consulta_299(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 299
	}

	function consulta_300(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 300
	}

	function consulta_301(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 301
	}

	function consulta_302(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 302
	}

	function consulta_303(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 303
	}

	function consulta_304(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 304
	}

	function consulta_305(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 305
	}

	function consulta_306(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 306
	}

	function consulta_307(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 307
	}

	function consulta_308(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 308
	}

	function consulta_309(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 309
	}

	function consulta_310(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 310
	}

	function consulta_311(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 311
	}

	function consulta_312(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 312
	}

	function consulta_313(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 313
	}

	function consulta_314(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 314
	}

	function consulta_315(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 315
	}

	function consulta_316(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 316
	}

	function consulta_317(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 317
	}

	function consulta_318(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 318
	}

	function consulta_319(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 319
	}

	function consulta_320(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 320
	}

	function consulta_321(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 321
	}

	function consulta_322(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 322
	}

	function consulta_323(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 323
	}

	function consulta_324(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 324
	}

	function consulta_325(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 325
	}

	function consulta_326(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 326
	}

	function consulta_327(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 327
	}

	function consulta_328(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 328
	}

	function consulta_329(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 329
	}

	function consulta_330(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 330
	}

	function consulta_331(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 331
	}

	function consulta_332(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 332
	}

	function consulta_333(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 333
	}

	function consulta_334(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 334
	}

	function consulta_335(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 335
	}

	function consulta_336(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 336
	}

	function consulta_337(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 337
	}

	function consulta_338(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 338
	}

	function consulta_339(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 339
	}

	function consulta_340(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 340
	}

	function consulta_341(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 341
	}

	function consulta_342(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 342
	}

	function consulta_343(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 343
	}

	function consulta_344(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 344
	}

	function consulta_345(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 345
	}

	function consulta_346(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 346
	}

	function consulta_347(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 347
	}

	function consulta_348(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 348
	}

	function consulta_349(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 349
	}

	function consulta_350(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 350
	}

	function consulta_351(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 351
	}

	function consulta_352(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 352
	}

	function consulta_353(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 353
	}

	function consulta_354(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 354
	}

	function consulta_355(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 355
	}

	function consulta_356(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 356
	}

	function consulta_357(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 357
	}

	function consulta_358(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 358
	}

	function consulta_359(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 359
	}

	function consulta_360(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 360
	}

	function consulta_361(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 361
	}

	function consulta_362(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 362
	}

	function consulta_363(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 363
	}

	function consulta_364(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 364
	}

	function consulta_365(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 365
	}

	function consulta_366(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 366
	}

	function consulta_367(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 367
	}

	function consulta_368(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 368
	}

	function consulta_369(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 369
	}

	function consulta_370(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 370
	}

	function consulta_371(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 371
	}

	function consulta_372(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 372
	}

	function consulta_373(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 373
	}

	function consulta_374(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 374
	}

	function consulta_375(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 375
	}

	function consulta_376(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 376
	}

	function consulta_377(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 377
	}

	function consulta_378(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 378
	}

	function consulta_379(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 379
	}

	function consulta_380(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 380
	}

	function consulta_381(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 381
	}

	function consulta_382(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 382
	}

	function consulta_383(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 383
	}

	function consulta_384(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 384
	}

	function consulta_385(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 385
	}

	function consulta_386(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 386
	}

	function consulta_387(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 387
	}

	function consulta_388(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 388
	}

	function consulta_389(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 389
	}

	function consulta_390(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 390
	}

	function consulta_391(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 391
	}

	function consulta_392(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 392
	}

	function consulta_393(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 393
	}

	function consulta_394(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 394
	}

	function consulta_395(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 395
	}

	function consulta_396(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 396
	}

	function consulta_397(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 397
	}

	function consulta_398(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 398
	}

	function consulta_399(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 399
	}

	function consulta_400(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 400
	}

	function consulta_401(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 401
	}

	function consulta_402(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 402
	}

	function consulta_403(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 403
	}

	function consulta_404(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 404
	}

	function consulta_405(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 405
	}

	function consulta_406(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 406
	}

	function consulta_407(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 407
	}

	function consulta_408(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 408
	}

	function consulta_409(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 409
	}

	function consulta_410(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 410
	}

	function consulta_411(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 411
	}

	function consulta_412(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 412
	}

	function consulta_413(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 413
	}

	function consulta_414(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 414
	}

	function consulta_415(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 415
	}

	function consulta_416(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 416
	}

	function consulta_417(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 417
	}

	function consulta_418(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 418
	}

	function consulta_419(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 419
	}

	function consulta_420(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 420
	}

	function consulta_421(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 421
	}

	function consulta_422(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 422
	}

	function consulta_423(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 423
	}

	function consulta_424(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 424
	}

	function consulta_425(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 425
	}

	function consulta_426(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 426
	}

	function consulta_427(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 427
	}

	function consulta_428(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 428
	}

	function consulta_429(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 429
	}

	function consulta_430(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 430
	}

	function consulta_431(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 431
	}

	function consulta_432(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 432
	}

	function consulta_433(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 433
	}

	function consulta_434(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 434
	}

	function consulta_435(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 435
	}

	function consulta_436(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 436
	}

	function consulta_437(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 437
	}

	function consulta_438(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 438
	}

	function consulta_439(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 439
	}

	function consulta_440(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 440
	}

	function consulta_441(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 441
	}

	function consulta_442(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 442
	}

	function consulta_443(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 443
	}

	function consulta_444(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 444
	}

	function consulta_445(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 445
	}

	function consulta_446(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 446
	}

	function consulta_447(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 447
	}

	function consulta_448(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 448
	}

	function consulta_449(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 449
	}

	function consulta_450(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 450
	}

	function consulta_451(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 451
	}

	function consulta_452(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 452
	}

	function consulta_453(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 453
	}

	function consulta_454(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 454
	}

	function consulta_455(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 455
	}

	function consulta_456(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 456
	}

	function consulta_457(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 457
	}

	function consulta_458(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 458
	}

	function consulta_459(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 459
	}

	function consulta_460(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 460
	}

	function consulta_461(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 461
	}

	function consulta_462(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 462
	}

	function consulta_463(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 463
	}

	function consulta_464(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 464
	}

	function consulta_465(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 465
	}

	function consulta_466(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 466
	}

	function consulta_467(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 467
	}

	function consulta_468(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 468
	}

	function consulta_469(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 469
	}

	function consulta_470(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 470
	}

	function consulta_471(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 471
	}

	function consulta_472(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 472
	}

	function consulta_473(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 473
	}

	function consulta_474(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 474
	}

	function consulta_475(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 475
	}

	function consulta_476(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 476
	}

	function consulta_477(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 477
	}

	function consulta_478(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 478
	}

	function consulta_479(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 479
	}

	function consulta_480(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-RejectSharingRequest())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 480
	}

	function consulta_481(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 481
	}

	function consulta_482(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 482
	}

	function consulta_483(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 483
	}

	function consulta_484(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 484
	}

	function consulta_485(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 485
	}

	function consulta_486(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 486
	}

	function consulta_487(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 487
	}

	function consulta_488(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 488
	}

	function consulta_489(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 489
	}

	function consulta_490(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 490
	}

	function consulta_491(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 491
	}

	function consulta_492(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 492
	}

	function consulta_493(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 493
	}

	function consulta_494(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 494
	}

	function consulta_495(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 495
	}

	function consulta_496(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 496
	}

	function consulta_497(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 497
	}

	function consulta_498(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-RejectSharingRequest())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 498
	}

	function consulta_499(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest()-BeginReviewProcess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 499
	}

	function consulta_500(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 500
	}

	function consulta_501(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 501
	}

	function consulta_502(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (Terminate())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 502
	}

	function consulta_503(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RevokeAccessFromThirdParty())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 503
	}

	function consulta_504(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ReleaseLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 504
	}

	function consulta_505(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RequestLockerAccess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 505
	}

	function consulta_506(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (RejectSharingRequest())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 506
	}

	function consulta_507(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (AcceptSharingRequest())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 507
	}

	function consulta_508(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 508
	}

	function consulta_509(address bankAgent, uint lockerIdentifier, uint imageCode, address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (init) ---_constructor_--> (UploadDocuments(lockerIdentifier, imageCode))
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 509
	}

	function consulta_510(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> (BeginReviewProcess())
		require(!construido);
		_constructor_(bankAgent);
		assert(!((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 510
	}

	function consulta_511(address bankAgent, address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_(bankAgent);
		assert(!((!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 511
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
