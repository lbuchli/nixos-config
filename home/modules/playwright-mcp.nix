{ pkgs, ... }:

{
  systemd.user.services.playwright-mcp = {
    Unit = {
      Description = "Playwright MCP Server (Firefox headless)";
      After = [ "network.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = ''
        ${pkgs.playwright-mcp}/bin/playwright-mcp \
          --browser=firefox \
          --isolated \
          --port=8931 \
          --headless \
          --viewport-size=1280x720
      '';
      Environment = [
        "PLAYWRIGHT_BROWSERS_PATH=${pkgs.playwright-driver.browsers}"
        "PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1"
      ];
      Restart = "on-failure";
      RestartSec = "3s";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
