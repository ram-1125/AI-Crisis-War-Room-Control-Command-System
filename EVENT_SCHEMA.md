# Event schema

Every stored signal uses the following common fields:

| Field | Type | Notes |
| --- | --- | --- |
| `event_type` | string | `text_report` or `vision_detection` |
| `source` | string | Signal producer, such as `text` or `vision_video` |
| `timestamp_ms` | integer | UTC Unix time in milliseconds |
| `location` | string | Normalized location or generated video id |
| `reporter` | string | Operator, sensor, or model name |
| `severity` | integer | Risk level from 1 through 5 |
| `message` | string | Human-readable observation |
| `confidence` | number | Confidence from 0.0 through 1.0 |

The local store adds an opaque `id` when returning an event. Incident aggregation considers reports inside the configured rolling activity window, groups them by location, and assigns `LOW`, `MEDIUM`, `HIGH`, or `CRITICAL` severity.
