"""Read-only structure checks for local stdio Claude Desktop MCP configuration."""

import argparse
import json
import os
from pathlib import Path


class DuplicateKey(ValueError):
    pass


class InvalidConstant(ValueError):
    pass


def reject_constant(_):
    raise InvalidConstant


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise DuplicateKey
        result[key] = value
    return result


def status(path):
    try:
        payload = json.loads(
            path.read_text(encoding="utf-8-sig"), object_pairs_hook=unique_keys, parse_constant=reject_constant
        )
    except FileNotFoundError:
        return {"state": "missing"}
    except (PermissionError, OSError):
        return {"state": "unreadable"}
    except DuplicateKey:
        return {"state": "duplicate_json_key"}
    except UnicodeError:
        return {"state": "invalid_encoding"}
    except InvalidConstant:
        return {"state": "invalid_json", "reason": "nonstandard_number"}
    except RecursionError:
        return {"state": "invalid_json", "reason": "nesting_limit"}
    except json.JSONDecodeError as error:
        return {"state": "invalid_json", "line": error.lineno, "column": error.colno}

    if not isinstance(payload, dict):
        return {"state": "invalid_root"}
    if "mcpServers" not in payload:
        return {"state": "mcp_servers_absent"}
    servers = payload["mcpServers"]
    if not isinstance(servers, dict):
        return {"state": "invalid_mcp_servers"}
    counts = {"entries": len(servers), "stdio_shape_ok": 0, "entry_invalid": 0,
              "command_invalid": 0, "args_invalid": 0, "env_invalid": 0}
    for entry in servers.values():
        if not isinstance(entry, dict):
            counts["entry_invalid"] += 1
            continue
        command = entry.get("command")
        args = entry.get("args", [])
        env = entry.get("env", {})
        if not isinstance(command, str) or not command.strip():
            counts["command_invalid"] += 1
        elif not isinstance(args, list) or any(not isinstance(arg, str) for arg in args):
            counts["args_invalid"] += 1
        elif not isinstance(env, dict) or any(not isinstance(value, str) for value in env.values()):
            counts["env_invalid"] += 1
        else:
            counts["stdio_shape_ok"] += 1
    return {"state": "checked_local_stdio_shape", **counts}


def inventory(roaming, local):
    candidates = [
        ("documented_roaming", roaming / "Claude"),
        ("reported_3p", local / "Claude-3p"),
        ("reported_msix_claude", local / "Claude-Data/Claude_pzs8sxrjxfjjc"),
        ("reported_msix_anthropic", local / "Claude-Data/AnthropicPBC.Claude_fnn82j28hfe8t"),
    ]
    return {kind: (directory / "claude_desktop_config.json").is_file() for kind, directory in candidates}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, help="Inspect only a file explicitly supplied by the reader")
    args = parser.parse_args()
    if args.config is not None:
        result = status(args.config)
    else:
        if not (os.environ.get("APPDATA") and os.environ.get("LOCALAPPDATA")):
            parser.error("APPDATA and LOCALAPPDATA are required for inventory mode")
        result = {"candidate_files": inventory(Path(os.environ["APPDATA"]), Path(os.environ["LOCALAPPDATA"]))}
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
