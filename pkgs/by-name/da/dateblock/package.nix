{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "dateblock";
  version = "2.2.0";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "caronc";
    repo = "dateblock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wEVbxLn03rhIuVPPxCwuZt6ZX/ot9dqopIjwNwP1IEM=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  pythonImportsCheck = [
    "dateblock"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A command-line tool and library that waits until a cron-style schedule matches. Unlike sleep, which waits for a specified duration, Dateblock waits until a scheduled point in time";
    homepage = "https://github.com/caronc/dateblock";
    changelog = "https://github.com/caronc/dateblock/blob/${finalAttrs.src.rev}/ChangeLog";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ ];
  };
})
