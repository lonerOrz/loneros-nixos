# https://github.com/NixOS/nixpkgs/pull/495124
final: prev:

let
  pythonForConan = prev.python3.override {
    packageOverrides = pyFinal: pyPrev: {
      patch-ng = pyPrev.patch-ng.overridePythonAttrs (_: {
        version = "1.18.1";
        src = prev.fetchPypi {
          pname = "patch-ng";
          version = "1.18.1";
          hash = "sha256-Uv1G7kb2yGZ2kmgsH9cTTtxlotLQhOvsHSlaYIf8ApE=";
        };
      });
    };
  };
in
{
  conan =
    (prev.conan.override {
      python3Packages = pythonForConan.pkgs;
    }).overrideAttrs
      (old: {
        version = "2.36.0";
        src = prev.fetchFromGitHub {
          owner = "conan-io";
          repo = "conan";
          tag = "2.36.0";
          hash = "sha256-mPtsq4kemEbno7+rk426Jm5uhS1HICB9Q6uGWbc8swg=";
        };
        propagatedBuildInputs =
          builtins.filter (p: p.pname or null != "python-dateutil") (old.propagatedBuildInputs or [ ])
          ++ [ pythonForConan.pkgs.truststore ];
      });
}
