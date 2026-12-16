{
  config,
  lib,
  pkgs,
  ...
}: {
  users.mutableUsers = false;

  users.users.root.hashedPassword = "!";

  age.secrets.aneekl-password.file = ../../../secrets/aneekl-password.age;
  users.users.aneekl = {
    isNormalUser = true;
    hashedPasswordFile = config.age.secrets.aneekl-password.path;
    extraGroups = [
      "wheel"
      "networkmanager"
      # "docker"
      "podman"
    ];
    packages = with pkgs; [
      tree
    ];
    openssh.authorizedKeys.keys = [
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAdEuHBz73sDBsVgukgjiOW9v3g4scUhOAU/WpbspTPZqpvSmti7B2hToir5yAs+7/UDTlP9L9EEewEnoYKLZkZw2l8tyOIyl+Mr8+bjCdTtGboqNEe2IhFr+3WJ2Y7s3mlRgY1CBJvd0rDCduRxEwZbfWLW0E6TCgD4U1wmeno1QWVQba9q0qsa65DGYXjs1zqWRhKn0Wpm/G7LlnvgTmO3VZmTRPPEJkUT24M3qJEH/lLg0LsVqyTdo2zysrmDdaRJZ/gDdI4qukhtNLljw5HjrQyvP6Bp2BO2NgsNVcdeXQWULezjMo6kfs0I6EmUarvR4pUSleaHGvLBK4h628SBWKcYTfCcRUBfAIFmwRljRgW815R5FCahFIaSWnjEvwTBS0edYF3b8OhcKxKCVu6Dg0Oy1+JDcrkXM4gQLVfaZ3wvS+sH5GwSsYu6kFCNC7uMpK8ML9n43jST7jwMo2b/eXMztiVHs6SsVQfsyBPoDBqL1Qu0E3f/iNJIzbj9FUTcDBzAQ/UscUQcVXjyB2kO8APtyR1ILZQ3zyTV5gGqPdQm/WwFT6fne8F3Pz5TUbKpHTc624KhDWtcTm97UGjPYSyVJMr26ntQbjL0LFJa4zov/B+OocDR0TPIuSzb0qiD7PpG4vhXC6zx7yZbdkRYHsbsvjvl1gSlz7e8698dXXPghMFuKsyWJPNUMW3oLv/81+e7Eq38iMpETLQOYA3XML6/fZJ7R3SL055uuyaX5LLV6ZniFa3KihzKgckMmQpcT5eyqkIC4XWONj9kJtmW76NSt0jv2We3c9I3Qu0eEY5Rk2lYSqfCdijAxSBu5ZzPsEhY9swNBgdFoMzjinV3s52wx/nQ3DS9yQ/uFogAmAp0etUjEFxSM0kccfIpqrKw2jQAn/T/Nb6tjrnlpFpRbsKObL92KOwoYj9EGmlc20c3b3dz/Lf74nSllzYCnm0Ir+dLtGVL5q1mv7Ig8or0YPv0ZLbI049NeERMHU27erYqsHr70/HEhM+1/q1pL2R3Rirlp83P7LjkSk3QPFCVdjdMb/tQ8fiinYss2hqVYLWXvK+GMmsnn55zEal+EK+Kh5RmvZGidnX4P57qBQJY86HE0YhfTuS4rpWnfi9GSWsdwgYSCYIv194ee3A1b7emt+jbR+VPHILCTzOKE/oTbB8qwTuxub99Sk8JLct1KbMPOz61OLLchloTnWbmWfgiWahnQMb718VNc0uDq+uMOnvn4XgRNyzrTSyMm8KFx6K0FF21a3oAJ3Bk4u1FbItp3b6YIJL/whzrVWx0BA8hMH9lq4jiYoElTtm+Jf1ihoY600mFqtehWNWJPQyyDO8zj6UVaC5QupxH8XPkDvG1Jq6si21pD13KSFz2ZK83Z6UFwarppf7zRPbk1MHkyZfRCL/Oed10IgooQoN1ZAQjsPoDd8ZamBp8NUt4FK+84CmjqN82cXv7RyLQjGcoj7zhNgZEmIwkl1LqNkFddywOHAXMStfDUxQzQuxqwxlvza0exBX/6p0tBhVSTAnK2Km8o9bBnON1dt3aL5/Hr4jEF5m9IZTiXu8fWPvpuUh7L2MpzDvQnp3feW8DeDGJnQkyuwVGv9FZoBat+5gX8MSlrf+iphaHLfZDaVyC0ZrGmQYrkH8GRNALX856vibK0GQynVr6BMXJ3G3df1nA+nO4hXzXeCRaqhnbmveobLap37hLmGOrIZDAFBJ1OKHc/JUARG67RP+/IrJTwiXlaZuZFq0fzoP7Tu1/lbvKxYtsWvewtLAFsGrg/tZmDXUwl4 aneekl014@gmail.com"
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };
}
