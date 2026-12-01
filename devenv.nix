{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  # https://devenv.sh/packages/
  packages = [
    pkgs.watchexec # file watcher, e.g. `watchexec -e gleam -- gleam test`
  ];

  # https://devenv.sh/languages/
  languages.gleam.enable = true;

  # Gleam's default target is the BEAM: Erlang runtime + rebar3 (needed by some deps).
  languages.erlang.enable = true;

  # Uncomment to also use the JavaScript target (`gleam run --target javascript`).
  # languages.javascript.enable = true;

  # https://devenv.sh/scripts/
  scripts.watch-test.exec = ''
    ${lib.getExe pkgs.watchexec} -e gleam -- gleam test
  '';

  enterShell = ''
    gleam --version
  '';

  # https://devenv.sh/tests/
  enterTest = ''
    gleam --version
    erl -noshell -eval 'io:format("OTP ~s~n", [erlang:system_info(otp_release)]), halt().'
  '';

  # https://devenv.sh/git-hooks/
  git-hooks.hooks.gleam-format = {
    enable = true;
    name = "gleam format";
    entry = "${config.languages.gleam.package}/bin/gleam format";
    files = "\\.gleam$";
  };

  # See full reference at https://devenv.sh/reference/options/
}
