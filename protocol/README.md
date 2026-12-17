# protocol

The wire protocol shared by the C++ controller and the Python nodes: the byte layout of every message
and the rules for sending them (framing, versioning, heartbeats). This is the single source of truth;
both languages implement it, and shared test vectors keep them in sync.
