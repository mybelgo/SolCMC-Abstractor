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
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested))))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.DocumentReview))))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested))))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 59
	}

	function consulta_60() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 60
	}

	function consulta_61() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 61
	}

	function consulta_62() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 62
	}

	function consulta_63() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 63
	}

	function consulta_64() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 64
	}

	function consulta_65() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 65
	}

	function consulta_66() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 66
	}

	function consulta_67() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 67
	}

	function consulta_68() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 68
	}

	function consulta_69() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 69
	}

	function consulta_70() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 70
	}

	function consulta_71() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 71
	}

	function consulta_72() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 72
	}

	function consulta_73() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 73
	}

	function consulta_74() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 74
	}

	function consulta_75() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 75
	}

	function consulta_76() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 77
	}

	function consulta_78() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 78
	}

	function consulta_79() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 79
	}

	function consulta_80() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 80
	}

	function consulta_81() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 81
	}

	function consulta_82() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 82
	}

	function consulta_83() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 83
	}

	function consulta_84() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 84
	}

	function consulta_85() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 85
	}

	function consulta_86() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 86
	}

	function consulta_87() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 87
	}

	function consulta_88() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 88
	}

	function consulta_89() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 89
	}

	function consulta_90() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 90
	}

	function consulta_91() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 91
	}

	function consulta_92() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 92
	}

	function consulta_93() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 93
	}

	function consulta_94() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 94
	}

	function consulta_95() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 95
	}

	function consulta_96() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 96
	}

	function consulta_97() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 97
	}

	function consulta_98() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 98
	}

	function consulta_99() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 99
	}

	function consulta_100() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 100
	}

	function consulta_101() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 101
	}

	function consulta_102() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 102
	}

	function consulta_103() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 103
	}

	function consulta_104() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 104
	}

	function consulta_105() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 105
	}

	function consulta_106() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 106
	}

	function consulta_107() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 107
	}

	function consulta_108() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 108
	}

	function consulta_109() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 109
	}

	function consulta_110() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 110
	}

	function consulta_111() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 111
	}

	function consulta_112() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 112
	}

	function consulta_113() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 113
	}

	function consulta_114() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 114
	}

	function consulta_115() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 115
	}

	function consulta_116() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 116
	}

	function consulta_117() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 117
	}

	function consulta_118() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 118
	}

	function consulta_119() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 119
	}

	function consulta_120() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 120
	}

	function consulta_121() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 121
	}

	function consulta_122() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 122
	}

	function consulta_123() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 123
	}

	function consulta_124() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 124
	}

	function consulta_125() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 125
	}

	function consulta_126() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 126
	}

	function consulta_127() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 127
	}

	function consulta_128() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 128
	}

	function consulta_129() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 129
	}

	function consulta_130() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 130
	}

	function consulta_131() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 131
	}

	function consulta_132() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 132
	}

	function consulta_133() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 133
	}

	function consulta_134() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 134
	}

	function consulta_135() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 135
	}

	function consulta_136() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 136
	}

	function consulta_137() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 137
	}

	function consulta_138() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 138
	}

	function consulta_139() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 139
	}

	function consulta_140() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 140
	}

	function consulta_141() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 141
	}

	function consulta_142() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 142
	}

	function consulta_143() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 143
	}

	function consulta_144() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 144
	}

	function consulta_145() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 145
	}

	function consulta_146() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 146
	}

	function consulta_147() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 147
	}

	function consulta_148() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 148
	}

	function consulta_149() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 149
	}

	function consulta_150() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 150
	}

	function consulta_151() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 151
	}

	function consulta_152() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 152
	}

	function consulta_153() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 153
	}

	function consulta_154() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 154
	}

	function consulta_155() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 155
	}

	function consulta_156() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 156
	}

	function consulta_157() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 157
	}

	function consulta_158() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 158
	}

	function consulta_159() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 159
	}

	function consulta_160() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 160
	}

	function consulta_161() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 161
	}

	function consulta_162() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 162
	}

	function consulta_163() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 163
	}

	function consulta_164() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 164
	}

	function consulta_165() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 165
	}

	function consulta_166() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 166
	}

	function consulta_167() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 167
	}

	function consulta_168() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 168
	}

	function consulta_169() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 169
	}

	function consulta_170() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 170
	}

	function consulta_171() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 171
	}

	function consulta_172() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 172
	}

	function consulta_173() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 173
	}

	function consulta_174() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 174
	}

	function consulta_175() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 175
	}

	function consulta_176() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 176
	}

	function consulta_177() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 177
	}

	function consulta_178() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 178
	}

	function consulta_179() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 179
	}

	function consulta_180() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 180
	}

	function consulta_181() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 181
	}

	function consulta_182() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 182
	}

	function consulta_183() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 183
	}

	function consulta_184() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 184
	}

	function consulta_185() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 185
	}

	function consulta_186() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 186
	}

	function consulta_187() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 187
	}

	function consulta_188() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 188
	}

	function consulta_189() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 189
	}

	function consulta_190() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 190
	}

	function consulta_191() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 191
	}

	function consulta_192() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 192
	}

	function consulta_193() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 193
	}

	function consulta_194() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 194
	}

	function consulta_195() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 195
	}

	function consulta_196() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 196
	}

	function consulta_197() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 197
	}

	function consulta_198() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 198
	}

	function consulta_199() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 199
	}

	function consulta_200() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 200
	}

	function consulta_201() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 201
	}

	function consulta_202() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 202
	}

	function consulta_203() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 203
	}

	function consulta_204() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 204
	}

	function consulta_205() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 205
	}

	function consulta_206() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 206
	}

	function consulta_207() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 207
	}

	function consulta_208() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 208
	}

	function consulta_209() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 209
	}

	function consulta_210() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 210
	}

	function consulta_211() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 211
	}

	function consulta_212() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 212
	}

	function consulta_213() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 213
	}

	function consulta_214() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 214
	}

	function consulta_215() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 215
	}

	function consulta_216() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 216
	}

	function consulta_217() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 217
	}

	function consulta_218() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 218
	}

	function consulta_219() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 219
	}

	function consulta_220() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 220
	}

	function consulta_221() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 221
	}

	function consulta_222() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 222
	}

	function consulta_223() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 223
	}

	function consulta_224() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 224
	}

	function consulta_225() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 225
	}

	function consulta_226() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 226
	}

	function consulta_227() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 227
	}

	function consulta_228() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 228
	}

	function consulta_229() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 229
	}

	function consulta_230() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 230
	}

	function consulta_231() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 231
	}

	function consulta_232() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 232
	}

	function consulta_233() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 233
	}

	function consulta_234() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 234
	}

	function consulta_235() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 235
	}

	function consulta_236() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 236
	}

	function consulta_237() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 237
	}

	function consulta_238() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 238
	}

	function consulta_239() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 239
	}

	function consulta_240() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 240
	}

	function consulta_241() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 241
	}

	function consulta_242() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 242
	}

	function consulta_243() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 243
	}

	function consulta_244() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 244
	}

	function consulta_245() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 245
	}

	function consulta_246() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 246
	}

	function consulta_247() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 247
	}

	function consulta_248() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 248
	}

	function consulta_249() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 249
	}

	function consulta_250() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 250
	}

	function consulta_251() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 251
	}

	function consulta_252() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 252
	}

	function consulta_253() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 253
	}

	function consulta_254() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 254
	}

	function consulta_255() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 255
	}

	function consulta_256() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 256
	}

	function consulta_257() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 257
	}

	function consulta_258() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 258
	}

	function consulta_259() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 259
	}

	function consulta_260() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 260
	}

	function consulta_261() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 261
	}

	function consulta_262() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 262
	}

	function consulta_263() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 263
	}

	function consulta_264() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 264
	}

	function consulta_265() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 265
	}

	function consulta_266() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 266
	}

	function consulta_267() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 267
	}

	function consulta_268() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 268
	}

	function consulta_269() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 269
	}

	function consulta_270() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 270
	}

	function consulta_271() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 271
	}

	function consulta_272() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 272
	}

	function consulta_273() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 273
	}

	function consulta_274() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 274
	}

	function consulta_275() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 275
	}

	function consulta_276() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 276
	}

	function consulta_277() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 277
	}

	function consulta_278() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 278
	}

	function consulta_279() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 279
	}

	function consulta_280() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 280
	}

	function consulta_281() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 281
	}

	function consulta_282() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 282
	}

	function consulta_283() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 283
	}

	function consulta_284() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 284
	}

	function consulta_285() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 285
	}

	function consulta_286() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 286
	}

	function consulta_287() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 287
	}

	function consulta_288() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 288
	}

	function consulta_289() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 289
	}

	function consulta_290() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 290
	}

	function consulta_291() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 291
	}

	function consulta_292() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 292
	}

	function consulta_293() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 293
	}

	function consulta_294() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 294
	}

	function consulta_295() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 295
	}

	function consulta_296() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 296
	}

	function consulta_297() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 297
	}

	function consulta_298() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 298
	}

	function consulta_299() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 299
	}

	function consulta_300() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 300
	}

	function consulta_301() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 301
	}

	function consulta_302() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 302
	}

	function consulta_303() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 303
	}

	function consulta_304() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 304
	}

	function consulta_305() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 305
	}

	function consulta_306() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 306
	}

	function consulta_307() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 307
	}

	function consulta_308() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 308
	}

	function consulta_309() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 309
	}

	function consulta_310() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 310
	}

	function consulta_311() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 311
	}

	function consulta_312() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 312
	}

	function consulta_313() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 313
	}

	function consulta_314() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 314
	}

	function consulta_315() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 315
	}

	function consulta_316() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 316
	}

	function consulta_317() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 317
	}

	function consulta_318() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 318
	}

	function consulta_319() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 319
	}

	function consulta_320() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 320
	}

	function consulta_321() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 321
	}

	function consulta_322() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 322
	}

	function consulta_323() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 323
	}

	function consulta_324() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 324
	}

	function consulta_325() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 325
	}

	function consulta_326() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 326
	}

	function consulta_327() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 327
	}

	function consulta_328() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 328
	}

	function consulta_329() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 329
	}

	function consulta_330() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 330
	}

	function consulta_331() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 331
	}

	function consulta_332() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 332
	}

	function consulta_333() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 333
	}

	function consulta_334() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 334
	}

	function consulta_335() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 335
	}

	function consulta_336() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 336
	}

	function consulta_337() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 337
	}

	function consulta_338() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 338
	}

	function consulta_339() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 339
	}

	function consulta_340() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 340
	}

	function consulta_341() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 341
	}

	function consulta_342() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 342
	}

	function consulta_343() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 343
	}

	function consulta_344() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 344
	}

	function consulta_345() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 345
	}

	function consulta_346() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 346
	}

	function consulta_347() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 347
	}

	function consulta_348() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 348
	}

	function consulta_349() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 349
	}

	function consulta_350() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 350
	}

	function consulta_351() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 351
	}

	function consulta_352() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 352
	}

	function consulta_353() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 353
	}

	function consulta_354() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 354
	}

	function consulta_355() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 355
	}

	function consulta_356() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 356
	}

	function consulta_357() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 357
	}

	function consulta_358() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 358
	}

	function consulta_359() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 359
	}

	function consulta_360() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 360
	}

	function consulta_361() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 361
	}

	function consulta_362() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 362
	}

	function consulta_363() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 363
	}

	function consulta_364() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 364
	}

	function consulta_365() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 365
	}

	function consulta_366() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 366
	}

	function consulta_367() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 367
	}

	function consulta_368() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 368
	}

	function consulta_369() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 369
	}

	function consulta_370() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 370
	}

	function consulta_371() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 371
	}

	function consulta_372() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 372
	}

	function consulta_373() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 373
	}

	function consulta_374() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 374
	}

	function consulta_375() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 375
	}

	function consulta_376() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 376
	}

	function consulta_377() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 377
	}

	function consulta_378() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 378
	}

	function consulta_379() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 379
	}

	function consulta_380() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 380
	}

	function consulta_381() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 381
	}

	function consulta_382() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 382
	}

	function consulta_383() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 383
	}

	function consulta_384() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 384
	}

	function consulta_385() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 385
	}

	function consulta_386() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 386
	}

	function consulta_387() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 387
	}

	function consulta_388() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 388
	}

	function consulta_389() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 389
	}

	function consulta_390() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 390
	}

	function consulta_391() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 391
	}

	function consulta_392() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 392
	}

	function consulta_393() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 393
	}

	function consulta_394() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 394
	}

	function consulta_395() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 395
	}

	function consulta_396() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 396
	}

	function consulta_397() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 397
	}

	function consulta_398() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 398
	}

	function consulta_399() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 399
	}

	function consulta_400() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 400
	}

	function consulta_401() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 401
	}

	function consulta_402() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 402
	}

	function consulta_403() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 403
	}

	function consulta_404() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 404
	}

	function consulta_405() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 405
	}

	function consulta_406() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 406
	}

	function consulta_407() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 407
	}

	function consulta_408() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 408
	}

	function consulta_409() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 409
	}

	function consulta_410() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 410
	}

	function consulta_411() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 411
	}

	function consulta_412() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 412
	}

	function consulta_413() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 413
	}

	function consulta_414() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 414
	}

	function consulta_415() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 415
	}

	function consulta_416() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 416
	}

	function consulta_417() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 417
	}

	function consulta_418() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 418
	}

	function consulta_419() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 419
	}

	function consulta_420() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 420
	}

	function consulta_421() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 421
	}

	function consulta_422() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 422
	}

	function consulta_423() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 423
	}

	function consulta_424() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 424
	}

	function consulta_425() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 425
	}

	function consulta_426() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 426
	}

	function consulta_427() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 427
	}

	function consulta_428() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 428
	}

	function consulta_429() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 429
	}

	function consulta_430() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 430
	}

	function consulta_431() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 431
	}

	function consulta_432() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 432
	}

	function consulta_433() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 433
	}

	function consulta_434() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 434
	}

	function consulta_435() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 435
	}

	function consulta_436() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 436
	}

	function consulta_437() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 437
	}

	function consulta_438() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 438
	}

	function consulta_439() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 439
	}

	function consulta_440() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 440
	}

	function consulta_441() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 441
	}

	function consulta_442() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 442
	}

	function consulta_443() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 443
	}

	function consulta_444() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 444
	}

	function consulta_445() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 445
	}

	function consulta_446() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 446
	}

	function consulta_447() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 447
	}

	function consulta_448() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 448
	}

	function consulta_449() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 449
	}

	function consulta_450() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 450
	}

	function consulta_451() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 451
	}

	function consulta_452() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 452
	}

	function consulta_453() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 453
	}

	function consulta_454() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 454
	}

	function consulta_455() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 455
	}

	function consulta_456() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 456
	}

	function consulta_457() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 457
	}

	function consulta_458() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 458
	}

	function consulta_459() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 459
	}

	function consulta_460() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 460
	}

	function consulta_461() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 461
	}

	function consulta_462() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 462
	}

	function consulta_463() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 463
	}

	function consulta_464() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 464
	}

	function consulta_465() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 465
	}

	function consulta_466() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 466
	}

	function consulta_467() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 467
	}

	function consulta_468() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 468
	}

	function consulta_469() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 469
	}

	function consulta_470() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 470
	}

	function consulta_471() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 471
	}

	function consulta_472() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 472
	}

	function consulta_473() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 473
	}

	function consulta_474() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 474
	}

	function consulta_475() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 475
	}

	function consulta_476() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 476
	}

	function consulta_477() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 477
	}

	function consulta_478() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 478
	}

	function consulta_479() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 479
	}

	function consulta_480() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 480
	}

	function consulta_481() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 481
	}

	function consulta_482() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 482
	}

	function consulta_483() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 483
	}

	function consulta_484() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 484
	}

	function consulta_485() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 485
	}

	function consulta_486() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 486
	}

	function consulta_487() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 487
	}

	function consulta_488() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 488
	}

	function consulta_489() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 489
	}

	function consulta_490() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 490
	}

	function consulta_491() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 491
	}

	function consulta_492() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 492
	}

	function consulta_493() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 493
	}

	function consulta_494() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 494
	}

	function consulta_495() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 495
	}

	function consulta_496() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 496
	}

	function consulta_497() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 497
	}

	function consulta_498() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 498
	}

	function consulta_499() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest()-BeginReviewProcess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 499
	}

	function consulta_500() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 500
	}

	function consulta_501() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 501
	}

	function consulta_502() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (Terminate())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 502
	}

	function consulta_503() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RevokeAccessFromThirdParty())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 503
	}

	function consulta_504() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ReleaseLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 504
	}

	function consulta_505() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RequestLockerAccess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 505
	}

	function consulta_506() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (RejectSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 506
	}

	function consulta_507() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (AcceptSharingRequest())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 507
	}

	function consulta_508() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 508
	}

	function consulta_509() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 509
	}

	function consulta_510() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> (BeginReviewProcess())
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 510
	}

	function consulta_511() consulta public {
		// (BeginReviewProcess()) ---BeginReviewProcess--> ()
		require((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview)))));
		BeginReviewProcess();
		assert(!((!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 511
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
