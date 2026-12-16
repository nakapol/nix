let
  aneekl = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE38WyRbG0Hgke9/Z8RoSNpwvMwyOTFK7Nd4AW4TJTHc aneekl014@gmail.com";
  amaterasu = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF+GMq5zPJ/nUTcJbkWnBerVlXLoQZXTifzOVEn20nUI root@amaterasu";
in
{
  "aneekl-password.age".publicKeys = [ aneekl amaterasu ];
  "proxy.env.age".publicKeys = [ aneekl amaterasu ];
  "misc.env.age".publicKeys = [ aneekl amaterasu ];
}
