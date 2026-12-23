"""Prepare a local FW132 cache from a user-supplied FIR directory."""
import argparse
from pathlib import Path

if __package__:
    from .fw132_cache import prepare
else:
    from fw132_cache import prepare


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('kind', choices=['fw132'])
    parser.add_argument('source', type=Path)
    args = parser.parse_args()
    print('Verified local FW132 cache:', prepare(args.source.resolve()))


if __name__ == '__main__':
    main()
