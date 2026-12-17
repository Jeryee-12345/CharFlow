#!/usr/bin/env python3
"""Extract Gowin STA endpoint counts and clock frequencies from the HTML report."""
from html.parser import HTMLParser
import argparse
import json
from pathlib import Path


class TextParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.tokens = []

    def handle_data(self, data):
        if data.strip():
            self.tokens.append(data.strip())


def read_summary(path):
    p = TextParser()
    p.feed(Path(path).read_text())
    x = p.tokens
    result = {}
    for key, label in [('setup_violated_endpoints', 'Numbers of Setup Violated Endpoints'),
                       ('hold_violated_endpoints', 'Numbers of Hold Violated Endpoints'),
                       ('paths_analyzed', 'Numbers of Paths Analyzed')]:
        result[key] = int(x[x.index(label)+1])
    start, end = x.index('Clock Summary:'), x.index('Max Frequency Summary:')
    result['clock_summary'] = x[start+1:end]
    result['timing_passed'] = result['setup_violated_endpoints'] == result['hold_violated_endpoints'] == 0
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('report', type=Path)
    a = p.parse_args()
    summary = read_summary(a.report)
    print(json.dumps(summary, indent=2))
    raise SystemExit(0 if summary['timing_passed'] else 1)


if __name__ == '__main__':
    main()
