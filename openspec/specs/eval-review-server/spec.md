# eval-review-server Specification

## Purpose

Sets how the local server for the skill eval review page behaves toward the rest of the machine.

## Requirements

### Requirement: Only the listener is stopped to free the port
When the viewer frees its port before starting, it SHALL stop only processes listening on that
port.

#### Scenario: A client is connected
- **WHEN** a server listens on the port and another process is connected to it
- **THEN** the server is stopped and the connected process keeps running
