{ config, lib, pkgs, ... }:

{
    console.colors = [
        "2e3440" "bf616a" "a3be8c" "ebcb8b" "5e81ac" "b48ead" "88c0d0" "d8dee9"
            "4c566a" "bf616a" "a3be8c" "ebcb8b" "81a1c1" "b48ead" "8fbcbb" "eceff4"
    ];
    console.earlySetup = true;

    services.displayManager.ly = {
        enable = true;
        x11Support = true;

        settings = {
            bg = 1;
            fg = 8;
            border_fg = 7;
            error_fg = 2;

            animation = "none";
            hide_borders = false;
            hide_key_hints = true;
            hide_version_string = true;
        };
    };
}
