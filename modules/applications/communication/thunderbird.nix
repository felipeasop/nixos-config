{
  den.aspects.thunderbird = {
    homeManager = {
      programs.thunderbird = {
        enable = true;
        profiles.default = {
          isDefault = true;
          settings."mail.shell.checkDefaultClient" = false;
        };
      };

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "x-scheme-handler/mailto" = "thunderbird.desktop";
          "message/rfc822" = "thunderbird.desktop";
        };
      };
    };
  };
}
