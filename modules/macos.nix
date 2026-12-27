{
  config,
  lib,
  pkgs,
  ...
}:
let
  ctrlOptShift = keyCode: {
    inherit keyCode;
    modifierFlags = 917504;
  };
  # An empty shortcut turns off the one Rectangle would use otherwise.
  none = { };
in
{
  options.dotfiles.macos.enable = lib.mkEnableOption "macOS and Rectangle settings" // {
    default = pkgs.stdenv.hostPlatform.isDarwin;
    defaultText = lib.literalExpression "pkgs.stdenv.hostPlatform.isDarwin";
  };

  config = lib.mkIf config.dotfiles.macos.enable {
    targets.darwin.defaults = {
      NSGlobalDomain = {
        ApplePressAndHoldEnabled = false;
        InitialKeyRepeat = 25;
        KeyRepeat = 2;
      };

      "com.apple.dock" = {
        autohide = true;
        autohide-delay = 0.0;
        largesize = 58;
        magnification = true;
        mineffect = "scale";
        minimize-to-application = true;
        mru-spaces = false;
        show-recents = false;
        tilesize = 44;
      };

      "com.apple.finder" = {
        AppleShowAllFiles = true;
        FXDefaultSearchScope = "SCcf";
        FXPreferredViewStyle = "Nlsv";
        NewWindowTarget = "PfHm";
        ShowPathbar = true;
        ShowStatusBar = true;
      };

      # Built-in and Bluetooth trackpads are configured separately.
      "com.apple.AppleMultitouchTrackpad" = {
        Clicking = true;
        TrackpadThreeFingerDrag = true;
        TrackpadThreeFingerHorizSwipeGesture = 0;
        TrackpadThreeFingerVertSwipeGesture = 0;
      };
      "com.apple.driver.AppleBluetoothMultitouch.trackpad" = {
        Clicking = true;
        TrackpadThreeFingerDrag = true;
        TrackpadThreeFingerHorizSwipeGesture = 0;
        TrackpadThreeFingerVertSwipeGesture = 0;
      };

      "com.knollsoft.Rectangle" = {
        SUAutomaticallyUpdate = true;
        SUEnableAutomaticChecks = true;
        alternateDefaultShortcuts = true;
        doubleClickTitleBar = 0;
        footprintAnimationDurationMultiplier = 0.75;
        gapSize = 1;
        hapticFeedbackOnSnap = 2;
        landscapeSnapAreas = ''[5,{"compound":-3},1,{"action":15},2,{"action":2},4,{"compound":-2},6,{"action":13},3,{"action":16},7,{"compound":-4},8,{"action":14}]'';
        launchOnLogin = true;
        subsequentExecutionMode = 3;
        # The welcome window would overwrite the shortcut settings.
        wasWelcomeDisplayed = true;

        leftHalf = ctrlOptShift 123;
        rightHalf = ctrlOptShift 124;
        maximize = ctrlOptShift 126;
        centerTwoThirds = ctrlOptShift 125;
        topLeft = ctrlOptShift 14;
        topRight = ctrlOptShift 15;
        bottomLeft = ctrlOptShift 2;
        bottomRight = ctrlOptShift 3;
        nextDisplay = ctrlOptShift 115;
        previousDisplay = ctrlOptShift 119;

        bottomHalf = none;
        center = none;
        centerThird = none;
        firstThird = none;
        firstTwoThirds = none;
        larger = none;
        lastThird = none;
        lastTwoThirds = none;
        maximizeHeight = none;
        smaller = none;
        topHalf = none;
      };
    };
  };
}
