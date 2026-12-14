{ pkgs, config, ... }:

let
  llama-port = 1147;
  llama-model = "unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS";

  llama-package = pkgs.llama-cpp.override {
    cudaSupport = true;
  };
in
{
  home.packages = [
    llama-package
  ];

  systemd.user.services.llama-server = {
    Unit = {
      Description = "llama.cpp server";
      After = [ "default.target" ];
    };

    Service = {
      # Placement for 12 GB VRAM + 32 GB RAM with UD-IQ4_XS
      # (20.5 GB weights resident, 11.5 GB engram read lazily from the SSD).
      # Benchmarked on the RTX 4070 SUPER (12 GB):
      #   -ngl all            -> dense/attention/embedding/MTP tensors on the GPU
      #   -cmoe               -> all MoE experts stay in host RAM
      #   --moe-cache-mib 5120-> 5 GiB of hot experts cached in VRAM. With
      #                          --moe-cache-cpu-share 0.95 the CPU computes 95%
      #                          of cache misses, which beats uploading experts
      #                          over PCIe and makes the cache learn over time.
      #   -t 8                -> CPU threads for the MoE misses (default 6 was
      #                          slower with the CPU share enabled)
      #   -c 131072           -> 128k context fits in ~11.2 GB VRAM with q8_0 KV
      # 5632 MiB cache also fits at 128k but leaves only ~0.6 GB headroom;
      # 5888 MiB and above OOM at 128k. Drop to 4096/6144 MiB cache if the
      # context is lowered to 64k/32k respectively.
      ExecStart = ''
        ${llama-package}/bin/llama-server \
          -hf ${llama-model} \
          --no-mmproj \
          --port ${toString llama-port} \
          --load-mode mmap \
          --lazy-mode on \
          -ot per_layer_token_embd=CPU \
          -fit off \
          -ngl all \
          -cmoe \
          --moe-cache-mib 4096 \
          --moe-cache-cpu-share 0.95 \
          -t 8 \
          -c 131072 \
          -n 32768 \
          -fa on \
          -np 1 \
          -ctk q8_0 \
          -ctv q8_0 \
          -ctkd q8_0 \
          -ctvd q8_0 \
          -ctxcp 64 \
          --no-warmup \
          --spec-type draft-mtp \
          --spec-draft-n-max 2 \
          --chat-template-kwargs '{"preserve_thinking": true}' \
          --temp 1.0 \
          --top-p 0.95 \
          --top-k 20 \
          --min-p 0.0 \
          --presence-penalty 0.0 \
          --repeat-penalty 1.0 \
          --offline 
      '';

      Restart = "on-failure";
      RestartSec = 5;

      WorkingDirectory = config.home.homeDirectory;

      StandardOutput = "journal";
      StandardError = "journal";
    };

    Install = {
      WantedBy = [ ];
    };
  };
}
