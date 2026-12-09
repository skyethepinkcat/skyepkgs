{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    types
    mkPackageOption
    ;
  cfg = config.services.apprise-api;
  finalPackage = cfg.package;
in

{
  options.services.apprise-api = {
    enable = mkEnableOption "apprise-api";
    package = mkPackageOption pkgs "apprise-api" { };
    settings = mkOption {
      default = null;
      type = types.nullOr types.json;
    };
    dataDir = mkOption {
      default = "/var/lib/apprise-api";
      type = types.pathWith {
        absolute = true;
        inStore = false;
      };
    };
    configDir = mkOption {
      default = "${cfg.dataDir}/config";
      type = types.pathWith {
        absolute = true;
        inStore = false;
      };
    };
    attachDir = mkOption {
      default = "${cfg.dataDir}/attach";
      type = types.pathWith {
        absolute = true;
        inStore = false;
      };
    };
    bind = lib.mkOption {
      type = types.str;
      default = "127.0.0.1:8001";
      example = "[::1]:8001";
      description = ''
        IP and port or Unix domain socket path to bind the HTTP socket to.

        ::: {.tip}
        This setting will be passed to gunicorn's [--bind] flag.
        :::

        [--bind]: https://gunicorn.org/reference/settings/#bind
      '';
    };
    gunicorn.extraArgs = lib.mkOption {
      type = types.attrsOf types.str;
      default = { };
      description = ''
        Extra arguments passed the Gunicorn process that runs Apprise Api.

        See <https://gunicorn.org/reference/settings/> for possible flags.
      '';
      example = lib.literalExpression ''
        {
          workers = 9;
        ];
      '';
    };

  };

  config = lib.mkIf cfg.enable {
    systemd.services = {
      apprise-api = {
        environment = {
          PYTHONPATH = cfg.package.pythonPath;

          APPRISE_CONFIG_DIR = cfg.configDir;
          APPRISE_ATTACH_DIR = cfg.attachDir;
        };

        wantedBy = [ "netbox.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = {
          # WorkingDirectory = "apprise-api";
          StateDirectory = "apprise-api";
          DynamicUser = true;
          ExecStart = toString (
            [
              (lib.getExe finalPackage.gunicorn)
              "core.wsgi:application"

            ]
            ++ lib.cli.toCommandLineGNU { } (
              {
                inherit (cfg) bind;
                pythonpath = "${finalPackage}/share/apprise-api/apprise_api";
              }
              // cfg.gunicorn.extraArgs
            )
          );
        };

      };
    };
  };
}
