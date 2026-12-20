{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:nixos/nixos-hardware";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    awww = {
      url = "git+https://codeberg.org/LGFae/awww";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, nixos-hardware, home-manager, ... }:
  let
    mkHost = hostParams@{ system, name, extraModules }: nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      system = hostParams.system;
      modules = [
        home-manager.nixosModules.home-manager
        ./system.nix
        (./hosts + ("/" + hostParams.name))
        {
          host.user = "maki";
          networking.hostName = hostParams.name;
        }
      ] ++ hostParams.extraModules;
    };
    mapHostParams = hostParams: {
      name = hostParams.name;
      value = mkHost hostParams;
    };
    mkNixosConfigurations = hosts: {
      nixosConfigurations = builtins.listToAttrs (map mapHostParams hosts);
    };
  in
  mkNixosConfigurations [
    {
      system = "x86_64-linux";
      name = "latte";
      extraModules = [];
    }
    {
      system = "x86_64-linux";
      name = "nano";
      extraModules = [ nixos-hardware.nixosModules.apple-t2 ];
    }
  ];
}
