{
  description = "My NixOS Flake Configuration";

  inputs = {
    # This pulls the 26.05 version of Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # This pulls Home Manager
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #hyprland.url = "git+file:///home/kusha/projects/Hyprland";
    hyprland.url = "github:hyprwm/Hyprland/v0.57.2";
    #hyprland.inputs.nixpkgs.follows = "nixpkgs";

    #ashell.url = "github:MalpenZibo/ashell/0.12.1";
    ashell.url = "git+file:///home/kusha/projects/ashell";
    catppuccin.url = "github:catppuccin/nix/release-26.11";
    nix-flatpak.url = "github:gmodena/nix-flatpak/v0.8.0";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    lanzaboote,
    ...
  } @ inputs: {
    # Replace 'nixos' with your actual hostname (usually 'nixos')
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;}; # This passes inputs to your modules
      modules = [
        inputs.nix-flatpak.nixosModules.nix-flatpak
        ./modules/flatpak.nix
        ./configuration.nix
        ./modules/hyprland.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {inherit inputs;};
          home-manager.users.kusha = import ./home.nix;
        }
        lanzaboote.nixosModules.lanzaboote
        ./modules/lanza.nix
      ];
    };
  };
}
