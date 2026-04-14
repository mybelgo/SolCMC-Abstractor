contract Stack {
    enum StateType { Empty, Normal, MoreThan50 }

    uint size;
    StateType State;

    constructor() public
    {
        size = 0;
        State = StateType.Empty;
    }

    function push() public
    {
        size = size + 1;
        if (size > 50) {
            State = StateType.MoreThan50;
        } else {
            State = StateType.Normal;
        }
    }

    function pop() public
    {
        if (size == 0) {
            revert();
        }
        size = size - 1;
        if (size == 0) {
            State = StateType.Empty;
        } else if (size > 50) {
            State = StateType.MoreThan50;
        } else {
            State = StateType.Normal;
        }
    }
}
