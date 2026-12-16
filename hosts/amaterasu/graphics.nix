{pkgs, ...}: {
  # Intel Jasper Lake (N5095) QuickSync / VA-API / OpenCL
  hardware.enableRedistributableFirmware = true;
  boot.kernelParams = ["i915.enable_guc=2"];

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };
}
