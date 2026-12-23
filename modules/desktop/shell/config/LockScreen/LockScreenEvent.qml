import QtQml

QtObject {
    enum Type {
        Input,
        Backspace,
        Submit,
        AuthSuccess,
        AuthFailed,
        AuthError,
        AuthUnavailable,
        RetryReady,
        Open
    }

    required property int type

    // Input
    property string text: ""
}
