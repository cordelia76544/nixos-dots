{...}: {
  services.asusd = {
    enable = true;
  };

  services.udev.extraHwdb = ''
    evdev:name:*:dmi:bvn*:bvr*:bd*:svnASUS*:pn*:*
      KEYBOARD_KEY_ff31007c=f20
      KEYBOARD_KEY_ff3100b2=home
      KEYBOARD_KEY_ff3100b3=end
  '';
}
