{ ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "10.0.0.11 10.0.0.12 10.0.0.13 10.0.0.14 cm4-node-* rk1-node-*" = {
        Port = 69;
      };
    };
  };
}
