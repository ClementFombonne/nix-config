{ self, ... }:
{
  flake.nixosModules.ollama =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # Pre-built CUDA binaries (ollama-cuda, CUDA libs) so they don't build from source
      nix.settings = lib.mkIf config.hardware.nvidia.enabled {
        extra-substituters = [
          "https://cache.nixos-cuda.org"
        ];
        extra-trusted-public-keys = [
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
      };

      services.ollama = {
        enable = true;
        package =
          if config.hardware.nvidia.enabled then
            pkgs.ollama-cuda
          else if (config.hardware.amdgpu.opencl.enable or false) then
            pkgs.ollama-rocm
          else
            pkgs.ollama-vulkan;
        host = "127.0.0.1";
        port = 11434;
        environmentVariables = {
          # Faster attention and ~2x smaller KV cache VRAM footprint
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_KV_CACHE_TYPE = "q8_0";
        };
      };
    };
}
