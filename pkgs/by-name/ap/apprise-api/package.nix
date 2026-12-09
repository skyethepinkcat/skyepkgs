{
  lib,
  python3,
  fetchFromGitHub,
  dateblock,
  nix-update-script,
}:
let
  py = python3.override {
    self = py;
    packageOverrides = _final: prev: { django = prev.django_6; };
  };
in
py.pkgs.buildPythonApplication (finalAttrs: {
  pname = "apprise-api";
  version = "2.1.0";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "caronc";
    repo = "apprise-api";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZQoI3r5sW4aLZRSynGNI7fPqLDQHyTMBeP3Wi5jFcEs=";
  };

  build-system = [
    py.pkgs.setuptools
  ];

  dependencies = with py.pkgs; [
    apprise
    cryptography
    dateblock
    django
    django-prometheus
    gevent
    gntp
    gunicorn
    holidays
    paho-mqtt
    pgpy
    pika
    requests
    slixmpp
    smpplib
  ];
  passthru = {
    pythonPath = py.pkgs.makePythonPath finalAttrs.passthru.dependencies;

    inherit (py.pkgs) gunicorn;

    updateScript = nix-update-script { };

  };

  optional-dependencies = with py.pkgs; {
    dev = [
      djlint
      jsbeautifier
      mock
      openapi-spec-validator
      playwright
      polib
      pytest
      pytest-cov
      pytest-django
      ruff
      tox
    ];
  };

  postInstall = ''
    mkdir -p $out/share/apprise-api
    cp -r . $out/share/apprise-api
    chmod +x $out/share/apprise-api/apprise_api/manage.py
    makeWrapper $out/share/apprise-api/apprise_api/manage.py $out/bin/apprise-api \
      --prefix PYTHONPATH : "$PYTHONPATH" \
  '';

  #lib/python3.14/site-packages/apprise_api
  pythonImportsCheck = [
    "apprise_api"
  ];

  meta = {
    description = "A lightweight REST framework that wraps the Apprise Notification Library";
    homepage = "https://github.com/caronc/apprise-api";
    changelog = "https://github.com/caronc/apprise-api/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "apprise-api";
  };
})
