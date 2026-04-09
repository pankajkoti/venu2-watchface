import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Main application class for the Venu 2 Watch Face
class VenuWatchFaceApp extends Application.AppBase {

    //! Constructor
    function initialize() {
        AppBase.initialize();
    }

    //! Called when the application starts
    //! @return The initial view for the app
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new VenuWatchFaceView()];
    }

    //! Called when the app is about to stop
    function onStop(state as Dictionary?) as Void {
    }

    //! Called when the app is started
    function onStart(state as Dictionary?) as Void {
    }
}

//! Return the app instance
function getApp() as VenuWatchFaceApp {
    return Application.getApp() as VenuWatchFaceApp;
}

