# nodes

Python processes that run alongside the controller: `supervisor/` (state machine, heartbeats, safe stop),
`vision/` (camera to cat position), and `audio/` (mic to meow events). They talk to each other and the
controller over the protocol in `protocol/`, using the shared code in `pylib/`.
