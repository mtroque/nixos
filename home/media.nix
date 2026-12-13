# Local media playback via mpv.
{ pkgs, ... }:

{
  programs.mpv = {
    enable = true;

    scripts = with pkgs.mpvScripts; [
      # Exposes playback state and controls over D-Bus so DMS's media widget
      # and media keys can control mpv.
      mpris

      # Modern on-screen UI (seekbar, track/subtitle pickers, chapter list)
      # with hover thumbnails from thumbfast.
      uosc
      thumbfast
    ];

    config = {
      # libplacebo + Vulkan on Wayland avoids NVIDIA EGL/OpenGL sync quirks
      # and gives proper 10-bit/HDR tone-mapping on the RTX 5070 Ti.
      vo = "gpu-next";
      gpu-api = "vulkan";

      # Use NVIDIA's native decoder directly rather than a VA-API bridge
      # (nvidia-vaapi-driver is not installed); mpv falls back to software
      # decode automatically if a codec isn't supported by NVDEC.
      hwdec = "nvdec";

      # Required by uosc so mpv's built-in OSC and seekbar don't draw over it;
      # border=no lets uosc own the minimal window controls, fitting niri.
      osc = "no";
      osd-bar = "no";
      border = "no";

      # Resume playback position when reopening a file, and hold the last
      # frame on EOF so niri doesn't abruptly collapse the column when a
      # video finishes.
      save-position-on-quit = true;
      keep-open = "yes";
    };
  };
}
