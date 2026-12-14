"""The feed each page listens to: its signals as they come, and the sweep for those who dropped away."""

import queue;
import time;
import from stdjac { caller }

glob FEED_SECONDS: float = 1500.0,
     QUIET_SECONDS: float = 10.0,
     GRACE_SECONDS: float = 8.0;

def:prot listen -> Iterator[Signal];

@schedule(interval=4.0)
def sweep_gone;
