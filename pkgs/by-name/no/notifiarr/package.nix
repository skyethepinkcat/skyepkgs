{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  fetchNpmDeps,
  nodejs,
  npmHooks,
}:

buildGoModule (finalAttrs: {
  pname = "notifiarr";
  version = "0.10.0";
  __structuredAttrs = true;
  nativeBuildInputs = [
    nodejs # in case scripts are run outside of a pnpm call
    npmHooks.npmBuildHook
    npmHooks.npmConfigHook
  ];

  # Tbh it might make the most sense to build dist as a seperate derivation for OPTIMAL CACHING but
  # it'd take more than 3 seconds
  preBuild = ''
    pushd ./frontend
      npm run build
      popd
  '';

  npmWorkspace = "./frontend";
  npmRoot = "./frontend";

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 2;
    hash = "sha256-shTMNR92nzuk2XLcoEwInEi7F5zIIhU+dHUZw1mlbyM=";
    sourceRoot = "${finalAttrs.src.name}/frontend";
  };
  src = fetchFromGitHub {
    owner = "Notifiarr";
    repo = "notifiarr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P643mTdhYvQEyNEbcn9sYFflpKy1QbxRZm7UajGEDsM=";
  };

  vendorHash = "sha256-KVrMPT6ysrVZhBXPObUabSppmcUGEh9XyFukO3RPzTg=";

  ldflags = [
    "-s"
    "-w"
    "-X golift.io/version.Version=${finalAttrs.version}"
    "-X golift.io/version.BuildDate=1970-01-01T00:00:00Z"
    "-X golift.io/version.BuildUser=unknown"
    # "-X golift.io/version.Revision=1"
     "-X 'golift.io/version.Branch=${finalAttrs.src.rev} (${finalAttrs.src.rev})'"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Client for Notifiarr.com";
    homepage = "https://github.com/Notifiarr/notifiarr";
    changelog = "https://github.com/Notifiarr/notifiarr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ skyethepinkcat ];
    mainProgram = "notifiarr";
  };
})
