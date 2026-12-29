class Obelo < Formula
  desc "Self-hosted media server for movies, TV, and music"
  homepage "https://github.com/goozakdev/obelo-server"
  version "0.99.7"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/goozakdev/obelo-server/releases/download/v0.99.7/obelo_0.99.7_darwin_arm64.tar.gz"
      sha256 "4e7139f8bc347babb76c5536d26327c77dcf963cc293b21e4afee4dc1322c311"
    end
    on_intel do
      url "https://github.com/goozakdev/obelo-server/releases/download/v0.99.7/obelo_0.99.7_darwin_amd64.tar.gz"
      sha256 "16f5eec2964125eb7278e6c82593ce23e8573e898b88279254a0f94e53ecdddb"
    end
  end

  depends_on :macos
  depends_on "ffmpeg"

  def install
    # Install only the obelo binary. The macOS release archive also bundles
    # ffmpeg and ffprobe for standalone tarball users, but installing them
    # into bin/ would collide with Homebrew's ffmpeg formula during `brew link`.
    # Homebrew supplies ffmpeg/ffprobe via `depends_on "ffmpeg"` and
    # `std_service_path_env` in the service block below.
    bin.install "obelo"
  end

  def post_install
    (var/"obelo").mkpath
    (etc/"obelo").mkpath

    env_file = etc/"obelo/obelo.env"
    return if env_file.exist?

    env_file.write <<~EOS
      # Obelo server configuration (loaded via OBELO_ENV_FILE).
      # Uncomment and edit values as needed, then restart the service:
      #   brew services restart obelo
      #
      # Explicit process environment variables take precedence over this file
      # (OBELO_DATA_DIR is set to #{var}/obelo by the Homebrew service).
      # Full reference: https://github.com/goozakdev/obelo-server#configuration

      # OBELO_LISTEN_ADDR=:8080
      # OBELO_HARDWARE_ACCEL=auto
      # OBELO_SCAN_INTERVAL=1h
      # OBELO_MAX_CONCURRENT_TRANSCODES=3
      # OBELO_METADATA_LANGUAGE=en-US
      # OBELO_TLS_MODE=off
      # OBELO_TRUSTED_PROXIES=
    EOS
  end

  def caveats
    <<~EOS
      Obelo listens on http://localhost:8080 by default.

      Configuration:  #{etc}/obelo/obelo.env
      Data directory: #{var}/obelo
      Log file:       #{var}/log/obelo.log

      To start Obelo now and restart at login:
        brew services start obelo

      After editing #{etc}/obelo/obelo.env, restart the service:
        brew services restart obelo
    EOS
  end

  service do
    run [opt_bin/"obelo"]
    keep_alive true
    working_dir var/"obelo"
    log_path var/"log/obelo.log"
    error_log_path var/"log/obelo.log"
    environment_variables OBELO_DATA_DIR: var/"obelo",
                          OBELO_ENV_FILE: etc/"obelo/obelo.env",
                          PATH:           std_service_path_env
  end

  test do
    port = free_port
    pid = spawn(
      {
        "OBELO_DATA_DIR"    => testpath.to_s,
        "OBELO_ENV_FILE"    => "",
        "OBELO_LISTEN_ADDR" => "127.0.0.1:#{port}",
      },
      bin/"obelo",
    )
    begin
      system "curl", "-fsS", "--retry", "10", "--retry-delay", "1", "--retry-connrefused",
             "-o", testpath/"server.json", "http://127.0.0.1:#{port}/api/v1/server"
      info = JSON.parse((testpath/"server.json").read)
      assert_equal version.to_s, info["version"]
      assert_includes info["supportedVersions"], 1
    ensure
      begin
        Process.kill("TERM", pid)
        Process.wait(pid)
      rescue Errno::ESRCH, Errno::ECHILD
        nil
      end
    end
  end
end
