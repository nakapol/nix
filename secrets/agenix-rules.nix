let
  aneekl = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE38WyRbG0Hgke9/Z8RoSNpwvMwyOTFK7Nd4AW4TJTHc aneekl014@gmail.com";
  tnas423 = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF+GMq5zPJ/nUTcJbkWnBerVlXLoQZXTifzOVEn20nUI root@TNAS423";
in
{
  "aneekl-password.age".publicKeys = [ aneekl tnas423 ];
  "proxy.env.age".publicKeys = [ aneekl tnas423 ];
  "misc.env.age".publicKeys = [ aneekl tnas423 ];
}
