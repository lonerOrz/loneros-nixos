{ pkgs, ... }:
pkgs.mkShell {
  buildInputs =
    # --- Node.js/JS ---
    (with pkgs; [
      nodejs
      yarn
      pnpm
      eslint_d
    ])
    ++
      # --- Python ---
      (with pkgs; [
        python3
        pyright
      ])
    ++ (with pkgs.python3Packages; [
      uv
      requests
      pyquery
      gpustat
      ruff
    ])
    ++
      # --- C/C++ ---
      (with pkgs; [
        gcc
        gdb
        clang
        lldb
        cmake
      ])
    ++
      # --- Lua ---
      (with pkgs; [
        lua
        luarocks
      ])
    ++
      # --- Rust ---
      (with pkgs; [
        rust-analyzer
        rustfmt
        clippy
      ]);

  shellHook = ''
    echo "🛠️ Welcome to the Dev Shell"
    export PYTHONBREAKPOINT=ipdb.set_trace
  '';
}
