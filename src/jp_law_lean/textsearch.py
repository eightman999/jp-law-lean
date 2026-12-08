"""複数の固定文字列を重複込みで探す簡易 Aho-Corasick。"""
from __future__ import annotations

from collections import deque
from typing import Dict, Iterable, Iterator, List, Tuple


class AhoCorasick:
    def __init__(self, patterns: Iterable[str]):
        self.patterns = sorted({p for p in patterns if p})
        self.goto: List[Dict[str, int]] = [{}]
        self.fail: List[int] = [0]
        self.output: List[List[str]] = [[]]
        for pattern in self.patterns:
            state = 0
            for char in pattern:
                state = self.goto[state].setdefault(char, len(self.goto))
                if state == len(self.goto):
                    self.goto.append({})
                    self.fail.append(0)
                    self.output.append([])
            self.output[state].append(pattern)

        queue = deque()
        for char, state in self.goto[0].items():
            queue.append(state)
            self.fail[state] = 0
        while queue:
            state = queue.popleft()
            for char, next_state in self.goto[state].items():
                queue.append(next_state)
                failure = self.fail[state]
                while failure and char not in self.goto[failure]:
                    failure = self.fail[failure]
                self.fail[next_state] = self.goto[failure].get(char, 0)
                self.output[next_state].extend(self.output[self.fail[next_state]])

    def scan(self, text: str) -> Iterator[Tuple[int, int, str]]:
        """(start, end, pattern) を yield する。"""
        state = 0
        for index, char in enumerate(text):
            while state and char not in self.goto[state]:
                state = self.fail[state]
            state = self.goto[state].get(char, 0)
            for pattern in self.output[state]:
                yield index + 1 - len(pattern), index + 1, pattern

    def find_any(self, text: str) -> set[str]:
        return {pattern for _start, _end, pattern in self.scan(text)}
