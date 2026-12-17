# pylib

Shared Python library used by both `nodes/` and `sim/`: message encoding and decoding for the protocol in
`protocol/`, validation of incoming messages, and small helpers such as connection setup and framing.
It never runs on its own; the nodes and the simulator import it.
