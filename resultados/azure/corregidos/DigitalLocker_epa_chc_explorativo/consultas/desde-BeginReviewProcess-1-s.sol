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

	function consulta_0(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview)))));  // Consulta 0
	}

	function consulta_1(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested))))));  // Consulta 1
	}

	function consulta_2(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.DocumentReview))))));  // Consulta 2
	}

	function consulta_3(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 3
	}

	function consulta_4(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 4
	}

	function consulta_5(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 5
	}

	function consulta_6(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 6
	}

	function consulta_7(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 7
	}

	function consulta_8(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 8
	}

	function consulta_9(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 9
	}

	function consulta_10(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 10
	}

	function consulta_11(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 11
	}

	function consulta_12(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested))))));  // Consulta 12
	}

	function consulta_13(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 13
	}

	function consulta_14(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 14
	}

	function consulta_15(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 15
	}

	function consulta_16(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 16
	}

	function consulta_17(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 17
	}

	function consulta_18(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 18
	}

	function consulta_19(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 19
	}

	function consulta_20(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 20
	}

	function consulta_21(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 21
	}

	function consulta_22(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 22
	}

	function consulta_23(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 23
	}

	function consulta_24(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 24
	}

	function consulta_25(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 25
	}

	function consulta_26(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 26
	}

	function consulta_27(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 27
	}

	function consulta_28(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 28
	}

	function consulta_29(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 29
	}

	function consulta_30(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 30
	}

	function consulta_31(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 31
	}

	function consulta_32(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 32
	}

	function consulta_33(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 33
	}

	function consulta_34(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 34
	}

	function consulta_35(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 35
	}

	function consulta_36(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 36
	}

	function consulta_37(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 37
	}

	function consulta_38(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 38
	}

	function consulta_39(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 39
	}

	function consulta_40(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 40
	}

	function consulta_41(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 41
	}

	function consulta_42(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 42
	}

	function consulta_43(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 43
	}

	function consulta_44(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 44
	}

	function consulta_45(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 45
	}

	function consulta_46(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 46
	}

	function consulta_47(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 47
	}

	function consulta_48(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 48
	}

	function consulta_49(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 49
	}

	function consulta_50(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 50
	}

	function consulta_51(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 51
	}

	function consulta_52(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 52
	}

	function consulta_53(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 53
	}

	function consulta_54(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 54
	}

	function consulta_55(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 55
	}

	function consulta_56(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 56
	}

	function consulta_57(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 57
	}

	function consulta_58(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 58
	}

	function consulta_59(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 59
	}

	function consulta_60(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 60
	}

	function consulta_61(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 61
	}

	function consulta_62(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 62
	}

	function consulta_63(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 63
	}

	function consulta_64(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 64
	}

	function consulta_65(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 65
	}

	function consulta_66(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 66
	}

	function consulta_67(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 67
	}

	function consulta_68(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 68
	}

	function consulta_69(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 69
	}

	function consulta_70(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 70
	}

	function consulta_71(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 71
	}

	function consulta_72(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 72
	}

	function consulta_73(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 73
	}

	function consulta_74(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 74
	}

	function consulta_75(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 75
	}

	function consulta_76(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 76
	}

	function consulta_77(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 77
	}

	function consulta_78(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 78
	}

	function consulta_79(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 79
	}

	function consulta_80(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 80
	}

	function consulta_81(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 81
	}

	function consulta_82(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 82
	}

	function consulta_83(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 83
	}

	function consulta_84(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 84
	}

	function consulta_85(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 85
	}

	function consulta_86(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 86
	}

	function consulta_87(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 87
	}

	function consulta_88(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 88
	}

	function consulta_89(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 89
	}

	function consulta_90(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 90
	}

	function consulta_91(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 91
	}

	function consulta_92(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 92
	}

	function consulta_93(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 93
	}

	function consulta_94(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 94
	}

	function consulta_95(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 95
	}

	function consulta_96(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 96
	}

	function consulta_97(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 97
	}

	function consulta_98(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 98
	}

	function consulta_99(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 99
	}

	function consulta_100(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 100
	}

	function consulta_101(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 101
	}

	function consulta_102(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 102
	}

	function consulta_103(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 103
	}

	function consulta_104(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 104
	}

	function consulta_105(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 105
	}

	function consulta_106(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 106
	}

	function consulta_107(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 107
	}

	function consulta_108(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 108
	}

	function consulta_109(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 109
	}

	function consulta_110(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 110
	}

	function consulta_111(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 111
	}

	function consulta_112(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 112
	}

	function consulta_113(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 113
	}

	function consulta_114(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 114
	}

	function consulta_115(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 115
	}

	function consulta_116(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 116
	}

	function consulta_117(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 117
	}

	function consulta_118(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 118
	}

	function consulta_119(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 119
	}

	function consulta_120(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 120
	}

	function consulta_121(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 121
	}

	function consulta_122(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 122
	}

	function consulta_123(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 123
	}

	function consulta_124(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 124
	}

	function consulta_125(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 125
	}

	function consulta_126(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 126
	}

	function consulta_127(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 127
	}

	function consulta_128(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 128
	}

	function consulta_129(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 129
	}

	function consulta_130(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 130
	}

	function consulta_131(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 131
	}

	function consulta_132(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 132
	}

	function consulta_133(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 133
	}

	function consulta_134(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 134
	}

	function consulta_135(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 135
	}

	function consulta_136(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 136
	}

	function consulta_137(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 137
	}

	function consulta_138(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 138
	}

	function consulta_139(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 139
	}

	function consulta_140(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 140
	}

	function consulta_141(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 141
	}

	function consulta_142(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 142
	}

	function consulta_143(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 143
	}

	function consulta_144(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 144
	}

	function consulta_145(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 145
	}

	function consulta_146(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 146
	}

	function consulta_147(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 147
	}

	function consulta_148(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 148
	}

	function consulta_149(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 149
	}

	function consulta_150(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 150
	}

	function consulta_151(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 151
	}

	function consulta_152(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 152
	}

	function consulta_153(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 153
	}

	function consulta_154(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 154
	}

	function consulta_155(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 155
	}

	function consulta_156(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 156
	}

	function consulta_157(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 157
	}

	function consulta_158(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 158
	}

	function consulta_159(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 159
	}

	function consulta_160(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 160
	}

	function consulta_161(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 161
	}

	function consulta_162(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 162
	}

	function consulta_163(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 163
	}

	function consulta_164(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 164
	}

	function consulta_165(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 165
	}

	function consulta_166(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 166
	}

	function consulta_167(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 167
	}

	function consulta_168(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 168
	}

	function consulta_169(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 169
	}

	function consulta_170(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 170
	}

	function consulta_171(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 171
	}

	function consulta_172(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 172
	}

	function consulta_173(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 173
	}

	function consulta_174(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 174
	}

	function consulta_175(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 175
	}

	function consulta_176(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 176
	}

	function consulta_177(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 177
	}

	function consulta_178(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 178
	}

	function consulta_179(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 179
	}

	function consulta_180(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 180
	}

	function consulta_181(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 181
	}

	function consulta_182(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 182
	}

	function consulta_183(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 183
	}

	function consulta_184(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 184
	}

	function consulta_185(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 185
	}

	function consulta_186(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 186
	}

	function consulta_187(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 187
	}

	function consulta_188(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 188
	}

	function consulta_189(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 189
	}

	function consulta_190(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 190
	}

	function consulta_191(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 191
	}

	function consulta_192(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 192
	}

	function consulta_193(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 193
	}

	function consulta_194(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 194
	}

	function consulta_195(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 195
	}

	function consulta_196(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 196
	}

	function consulta_197(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 197
	}

	function consulta_198(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 198
	}

	function consulta_199(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 199
	}

	function consulta_200(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 200
	}

	function consulta_201(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 201
	}

	function consulta_202(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 202
	}

	function consulta_203(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 203
	}

	function consulta_204(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 204
	}

	function consulta_205(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 205
	}

	function consulta_206(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 206
	}

	function consulta_207(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 207
	}

	function consulta_208(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 208
	}

	function consulta_209(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 209
	}

	function consulta_210(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 210
	}

	function consulta_211(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 211
	}

	function consulta_212(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 212
	}

	function consulta_213(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 213
	}

	function consulta_214(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 214
	}

	function consulta_215(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 215
	}

	function consulta_216(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 216
	}

	function consulta_217(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 217
	}

	function consulta_218(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 218
	}

	function consulta_219(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 219
	}

	function consulta_220(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 220
	}

	function consulta_221(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 221
	}

	function consulta_222(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 222
	}

	function consulta_223(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 223
	}

	function consulta_224(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 224
	}

	function consulta_225(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 225
	}

	function consulta_226(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 226
	}

	function consulta_227(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 227
	}

	function consulta_228(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 228
	}

	function consulta_229(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 229
	}

	function consulta_230(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 230
	}

	function consulta_231(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 231
	}

	function consulta_232(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 232
	}

	function consulta_233(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 233
	}

	function consulta_234(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 234
	}

	function consulta_235(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 235
	}

	function consulta_236(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 236
	}

	function consulta_237(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 237
	}

	function consulta_238(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 238
	}

	function consulta_239(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 239
	}

	function consulta_240(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 240
	}

	function consulta_241(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 241
	}

	function consulta_242(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 242
	}

	function consulta_243(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 243
	}

	function consulta_244(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 244
	}

	function consulta_245(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 245
	}

	function consulta_246(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 246
	}

	function consulta_247(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 247
	}

	function consulta_248(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 248
	}

	function consulta_249(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 249
	}

	function consulta_250(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 250
	}

	function consulta_251(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 251
	}

	function consulta_252(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 252
	}

	function consulta_253(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 253
	}

	function consulta_254(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 254
	}

	function consulta_255(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 255
	}

	function consulta_256(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 256
	}

	function consulta_257(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 257
	}

	function consulta_258(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 258
	}

	function consulta_259(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 259
	}

	function consulta_260(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 260
	}

	function consulta_261(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 261
	}

	function consulta_262(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 262
	}

	function consulta_263(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 263
	}

	function consulta_264(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 264
	}

	function consulta_265(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 265
	}

	function consulta_266(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 266
	}

	function consulta_267(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 267
	}

	function consulta_268(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 268
	}

	function consulta_269(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 269
	}

	function consulta_270(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 270
	}

	function consulta_271(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 271
	}

	function consulta_272(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 272
	}

	function consulta_273(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 273
	}

	function consulta_274(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 274
	}

	function consulta_275(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 275
	}

	function consulta_276(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 276
	}

	function consulta_277(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 277
	}

	function consulta_278(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 278
	}

	function consulta_279(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 279
	}

	function consulta_280(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 280
	}

	function consulta_281(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 281
	}

	function consulta_282(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 282
	}

	function consulta_283(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 283
	}

	function consulta_284(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 284
	}

	function consulta_285(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 285
	}

	function consulta_286(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 286
	}

	function consulta_287(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 287
	}

	function consulta_288(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 288
	}

	function consulta_289(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 289
	}

	function consulta_290(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 290
	}

	function consulta_291(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 291
	}

	function consulta_292(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 292
	}

	function consulta_293(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 293
	}

	function consulta_294(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 294
	}

	function consulta_295(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 295
	}

	function consulta_296(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 296
	}

	function consulta_297(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 297
	}

	function consulta_298(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 298
	}

	function consulta_299(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 299
	}

	function consulta_300(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 300
	}

	function consulta_301(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 301
	}

	function consulta_302(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 302
	}

	function consulta_303(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 303
	}

	function consulta_304(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 304
	}

	function consulta_305(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 305
	}

	function consulta_306(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 306
	}

	function consulta_307(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 307
	}

	function consulta_308(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 308
	}

	function consulta_309(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 309
	}

	function consulta_310(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 310
	}

	function consulta_311(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 311
	}

	function consulta_312(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 312
	}

	function consulta_313(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 313
	}

	function consulta_314(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 314
	}

	function consulta_315(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 315
	}

	function consulta_316(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 316
	}

	function consulta_317(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 317
	}

	function consulta_318(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 318
	}

	function consulta_319(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 319
	}

	function consulta_320(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 320
	}

	function consulta_321(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 321
	}

	function consulta_322(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 322
	}

	function consulta_323(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 323
	}

	function consulta_324(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 324
	}

	function consulta_325(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 325
	}

	function consulta_326(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 326
	}

	function consulta_327(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 327
	}

	function consulta_328(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 328
	}

	function consulta_329(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 329
	}

	function consulta_330(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 330
	}

	function consulta_331(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 331
	}

	function consulta_332(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 332
	}

	function consulta_333(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 333
	}

	function consulta_334(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 334
	}

	function consulta_335(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 335
	}

	function consulta_336(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 336
	}

	function consulta_337(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 337
	}

	function consulta_338(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 338
	}

	function consulta_339(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 339
	}

	function consulta_340(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 340
	}

	function consulta_341(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 341
	}

	function consulta_342(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 342
	}

	function consulta_343(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 343
	}

	function consulta_344(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 344
	}

	function consulta_345(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 345
	}

	function consulta_346(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 346
	}

	function consulta_347(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 347
	}

	function consulta_348(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 348
	}

	function consulta_349(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 349
	}

	function consulta_350(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 350
	}

	function consulta_351(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 351
	}

	function consulta_352(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 352
	}

	function consulta_353(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 353
	}

	function consulta_354(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 354
	}

	function consulta_355(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 355
	}

	function consulta_356(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 356
	}

	function consulta_357(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 357
	}

	function consulta_358(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 358
	}

	function consulta_359(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 359
	}

	function consulta_360(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 360
	}

	function consulta_361(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 361
	}

	function consulta_362(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 362
	}

	function consulta_363(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 363
	}

	function consulta_364(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 364
	}

	function consulta_365(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 365
	}

	function consulta_366(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 366
	}

	function consulta_367(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 367
	}

	function consulta_368(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 368
	}

	function consulta_369(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 369
	}

	function consulta_370(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 370
	}

	function consulta_371(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 371
	}

	function consulta_372(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 372
	}

	function consulta_373(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 373
	}

	function consulta_374(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 374
	}

	function consulta_375(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 375
	}

	function consulta_376(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 376
	}

	function consulta_377(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 377
	}

	function consulta_378(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 378
	}

	function consulta_379(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 379
	}

	function consulta_380(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 380
	}

	function consulta_381(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 381
	}

	function consulta_382(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 382
	}

	function consulta_383(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 383
	}

	function consulta_384(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 384
	}

	function consulta_385(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 385
	}

	function consulta_386(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 386
	}

	function consulta_387(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 387
	}

	function consulta_388(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 388
	}

	function consulta_389(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 389
	}

	function consulta_390(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 390
	}

	function consulta_391(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 391
	}

	function consulta_392(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 392
	}

	function consulta_393(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 393
	}

	function consulta_394(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 394
	}

	function consulta_395(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 395
	}

	function consulta_396(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 396
	}

	function consulta_397(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 397
	}

	function consulta_398(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 398
	}

	function consulta_399(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 399
	}

	function consulta_400(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 400
	}

	function consulta_401(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 401
	}

	function consulta_402(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 402
	}

	function consulta_403(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 403
	}

	function consulta_404(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 404
	}

	function consulta_405(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 405
	}

	function consulta_406(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 406
	}

	function consulta_407(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 407
	}

	function consulta_408(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 408
	}

	function consulta_409(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 409
	}

	function consulta_410(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 410
	}

	function consulta_411(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 411
	}

	function consulta_412(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 412
	}

	function consulta_413(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 413
	}

	function consulta_414(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 414
	}

	function consulta_415(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 415
	}

	function consulta_416(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 416
	}

	function consulta_417(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 417
	}

	function consulta_418(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 418
	}

	function consulta_419(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 419
	}

	function consulta_420(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 420
	}

	function consulta_421(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 421
	}

	function consulta_422(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 422
	}

	function consulta_423(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 423
	}

	function consulta_424(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 424
	}

	function consulta_425(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 425
	}

	function consulta_426(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 426
	}

	function consulta_427(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 427
	}

	function consulta_428(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 428
	}

	function consulta_429(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 429
	}

	function consulta_430(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 430
	}

	function consulta_431(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 431
	}

	function consulta_432(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 432
	}

	function consulta_433(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 433
	}

	function consulta_434(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 434
	}

	function consulta_435(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 435
	}

	function consulta_436(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 436
	}

	function consulta_437(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 437
	}

	function consulta_438(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 438
	}

	function consulta_439(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 439
	}

	function consulta_440(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 440
	}

	function consulta_441(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 441
	}

	function consulta_442(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 442
	}

	function consulta_443(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 443
	}

	function consulta_444(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 444
	}

	function consulta_445(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 445
	}

	function consulta_446(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 446
	}

	function consulta_447(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 447
	}

	function consulta_448(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 448
	}

	function consulta_449(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 449
	}

	function consulta_450(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 450
	}

	function consulta_451(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 451
	}

	function consulta_452(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 452
	}

	function consulta_453(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 453
	}

	function consulta_454(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 454
	}

	function consulta_455(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 455
	}

	function consulta_456(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 456
	}

	function consulta_457(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 457
	}

	function consulta_458(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 458
	}

	function consulta_459(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 459
	}

	function consulta_460(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 460
	}

	function consulta_461(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 461
	}

	function consulta_462(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 462
	}

	function consulta_463(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 463
	}

	function consulta_464(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 464
	}

	function consulta_465(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 465
	}

	function consulta_466(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 466
	}

	function consulta_467(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 467
	}

	function consulta_468(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 468
	}

	function consulta_469(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 469
	}

	function consulta_470(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 470
	}

	function consulta_471(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 471
	}

	function consulta_472(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 472
	}

	function consulta_473(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 473
	}

	function consulta_474(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 474
	}

	function consulta_475(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 475
	}

	function consulta_476(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 476
	}

	function consulta_477(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 477
	}

	function consulta_478(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 478
	}

	function consulta_479(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 479
	}

	function consulta_480(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 480
	}

	function consulta_481(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 481
	}

	function consulta_482(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 482
	}

	function consulta_483(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 483
	}

	function consulta_484(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 484
	}

	function consulta_485(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 485
	}

	function consulta_486(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 486
	}

	function consulta_487(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 487
	}

	function consulta_488(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 488
	}

	function consulta_489(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 489
	}

	function consulta_490(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 490
	}

	function consulta_491(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 491
	}

	function consulta_492(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 492
	}

	function consulta_493(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 493
	}

	function consulta_494(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 494
	}

	function consulta_495(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 495
	}

	function consulta_496(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 496
	}

	function consulta_497(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 497
	}

	function consulta_498(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 498
	}

	function consulta_499(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 499
	}

	function consulta_500(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 500
	}

	function consulta_501(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 501
	}

	function consulta_502(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 502
	}

	function consulta_503(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 503
	}

	function consulta_504(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 504
	}

	function consulta_505(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 505
	}

	function consulta_506(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 506
	}

	function consulta_507(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 507
	}

	function consulta_508(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 508
	}

	function consulta_509(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 509
	}

	function consulta_510(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 510
	}

	function consulta_511(address thirdPartyRequestor, uint expirationTimestamp, uint lockerIdentifier, uint imageCode) consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> ()
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 511
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
