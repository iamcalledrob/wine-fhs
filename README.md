# wine-fhs

Wrap prebuilt Wine tarballs in an FHS environment for NixOS.
Lets you use builds like [kron4ek](https://github.com/Kron4ek/Wine-Builds)'s easily,
even though they were not built for NixOS.

Works well with [winebox](https://github.com/iamcalledrob/winebox).

## Usage

### Add wine-fhs as an input to your flake.nix
```nix
inputs.wine-fhs.url = "git+https://robmason.co.uk/wine-fhs";
```

### System-wide install
Add to configuration.nix, or wherever you want.
```nix
environment.systemPackages = [
  (wine-fhs.lib.wrapWineFhs {
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
    url = "https://github.com/Kron4ek/Wine-Builds/releases/download/11.10/wine-11.10-staging-tkg-amd64.tar.xz";
    hash = "sha256-OvqM6rZX2CM736fMvTzDZhC127rhJc9VUwLWLddIG0w=";
    version = "11.10-kron4ek-staging-tkg";
  })
];
```

### Winebox usage
Use a specific wine release with a [winebox](https://github.com/iamcalledrob/winebox) wrapped app.

```nix
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
  kron4ek-wine-staging-tkg = inputs.wine-fhs.lib.wrapWineFhs {
    inherit pkgs;
    url = "https://github.com/Kron4ek/Wine-Builds/releases/download/11.10/wine-11.10-staging-tkg-amd64.tar.xz";
    hash = "sha256-OvqM6rZX2CM736fMvTzDZhC127rhJc9VUwLWLddIG0w=";
    version = "11.10-kron4ek-staging-tkg";
  };
in {

  winebox.apps.notepad = {
    image       = "/path/to/winebox-prefix-image.qcow2";
    cmd         = ''C:\Windows\Notepad.exe'';
    wine        = "${kron4ek-wine-staging-tkg}/bin/wine";
    desktopName = "Notepad";
  };

}
```

### Hash
As with a lot of stuff on NixOS, you'll need to supply a hash for the downloaded tarball.
Providing an empty hash string will return an error with the actual hash, which
you can sub in to the hash field.


## TODOs
[ ] Potentially config to allow for additional "wineLibs" dependencies to be specified