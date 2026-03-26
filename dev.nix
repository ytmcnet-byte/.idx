{ pkgs }:

{
  # Basic packages
  packages = with pkgs; [
    proot
    proot-static
    bash
    coreutils
    wget
    curl
    git
  ];

  # Environment variables (stable behavior ke liye)
  env = {
    PROOT_NO_SECCOMP = "1";   # important for compatibility
    PROOT_TMP_DIR = "/tmp";   # fix temp issues
  };

  # IDX lifecycle hooks
  idx = {
    extensions = [ ];
    
    workspace = {
      onCreate = {
        install-proot = ''
          echo "Setting up proot environment..."

          # Create rootfs dir (invariant)
          mkdir -p $HOME/proot-rootfs

          # Example: download minimal rootfs (Ubuntu)
          if [ ! -f "$HOME/proot-rootfs/.installed" ]; then
            echo "Downloading rootfs..."
            wget -O rootfs.tar.gz https://partner-images.canonical.com/core/jammy/current/ubuntu-jammy-core-cloudimg-amd64-root.tar.gz
            
            mkdir -p $HOME/proot-rootfs/ubuntu
            tar -xzf rootfs.tar.gz -C $HOME/proot-rootfs/ubuntu
            
            touch $HOME/proot-rootfs/.installed
          fi
        '';
      };
    };
  };

  # Optional shell hook
  shellHook = ''
    echo "Proot environment ready ✅"

    alias start-proot="proot -S $HOME/proot-rootfs/ubuntu /bin/bash"
  '';
}
