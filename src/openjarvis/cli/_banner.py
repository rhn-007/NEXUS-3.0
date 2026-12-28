"""NEXUS startup banner — a compact neural-core mark and wordmark."""

from __future__ import annotations

_BANNER_LINES = (
    r"   [bright_yellow]╭─────╮[/bright_yellow]      [bold bright_white]N   N  EEEEE  X   X  U   U  SSSS[/]",
    r"  [bright_yellow]╱[/bright_yellow] [bright_yellow]╭───╮[/bright_yellow] [bright_yellow]╲[/bright_yellow]    [bold bright_white]NN  N  E       X X   U   U  S[/]",
    r" [bright_yellow]│[/bright_yellow]  [bright_white]◉[/]  [bright_yellow]│[/bright_yellow]  [bold bright_white]N N N  EEEE     X    U   U  SSS[/]",
    r"  [bright_yellow]╲[/bright_yellow] [bright_yellow]╰───╯[/bright_yellow] [bright_yellow]╱[/bright_yellow]    [bold bright_white]N  NN  E       X X   U   U    S[/]",
    r"   [bright_yellow]╰─────╯[/bright_yellow]      [bold bright_white]N   N  EEEEE  X   X   UUU   SSSS[/]  [dim]Personal AI on your machine[/]",
)

_PLAIN_BANNER = (
    "   ╭─────╮      N   N  EEEEE  X   X  U   U  SSSS",
    "  ╱ ╭───╮ ╲     NN  N  E       X X   U   U  S",
    " │  ◉  │  │     N N N  EEEE     X    U   U  SSS",
    "  ╲ ╰───╯ ╱     N  NN  E       X X   U   U    S",
    "   ╰─────╯      N   N  EEEEE  X   X   UUU   SSSS  Personal AI on your machine",
)


def print_banner(quiet: bool = False) -> None:
    """Print the NEXUS startup banner. No-op when quiet."""
    if quiet:
        return
    try:
        from rich.console import Console

        console = Console()
        for line in _BANNER_LINES:
            console.print(line, highlight=False)
        console.print()
    except ImportError:
        for line in _PLAIN_BANNER:
            print(line)
        print()
