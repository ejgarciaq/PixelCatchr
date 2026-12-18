import os
import sys
from pathlib import Path


def _quote_desktop_argument(value: str) -> str:
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


def _linux_autostart_command() -> str:
    executable = Path(sys.executable).resolve()

    if getattr(sys, "frozen", False):
        return _quote_desktop_argument(str(executable))

    project_root = Path(__file__).resolve().parent.parent
    script = project_root / "run.py"
    return " ".join(
        (
            _quote_desktop_argument(str(executable)),
            _quote_desktop_argument(str(script)),
        )
    )


def update_linux_autostart(enable: bool) -> None:
    config_home = os.environ.get("XDG_CONFIG_HOME")
    if config_home:
        autostart_dir = Path(config_home).expanduser() / "autostart"
    else:
        autostart_dir = Path.home() / ".config" / "autostart"

    desktop_file = autostart_dir / "pixelcatchr.desktop"

    if not enable:
        desktop_file.unlink(missing_ok=True)
        return

    autostart_dir.mkdir(parents=True, exist_ok=True)
    desktop_file.write_text(
        "\n".join(
            (
                "[Desktop Entry]",
                "Type=Application",
                "Name=PixelCatchr",
                "Comment=Screen capture and annotation tool",
                f"Exec={_linux_autostart_command()}",
                "Icon=pixelcatchr",
                "Terminal=false",
                "Hidden=false",
                "X-GNOME-Autostart-enabled=true",
                "",
            )
        ),
        encoding="utf-8",
    )
