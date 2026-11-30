# Government Portal API Integration Guide

> **Audience:** Government mobile/web app developers
>
> **Roles:** `ROLE-GOVERNMENT-OFFICER`, `ROLE-GOVT-AGENCY`
>
> **Base URL:** `https://api.vmovexa.com/api/v1`
>
> **Local URL:** `http://localhost:4000/api/v1`
>
> **Authentication:** `Authorization: Bearer <access_token>`
>
> **Updated:** 2026-11-30
>
> **Source:** Current backend routes, validation schemas, and geofencing service

This guide contains only Government Portal integration details. Super Admin-only actions are clearly marked and must not be exposed as government-officer actions.

## 1. Response format and errors

Successful responses generally use:

```json
{ "success": true, "message": "Optional message", "data": {} }
```

| HTTP status | Meaning |
|---|---|
| `400` / `422` | Invalid request or validation failure |
| `401` | Missing/expired token |
| `403` | Missing capability or tenant access |
| `404` | Record unavailable in the current tenant |
| `409` | Area, inventory, or schedule conflict |

Tenant scope comes from the authenticated session. Do not send or trust a client-selected tenant ID.

## 2. Government permissions

| Backend capability | Government permission |
|---|---|
| `campaigns.read` | `government.campaigns.view` |
| `campaigns.create` | `government.campaigns.create` |
| `campaigns.update` | `government.campaigns.update` |
| `campaigns.delete` | `government.campaigns.delete` |
| `campaigns.submit` | `government.campaigns.create` |
| `campaigns.run` | `government.campaigns.update` |
| `campaigns.pay` | `government.campaigns.update` |
| `campaigns.analytics` | `government.analytics.view` or `government.dashboard.view` |
| `tracking.read` | `government.tracking.view` |
| `emergency.read/create/update/revoke/delete` | Corresponding `government.emergency.*` permission |

## 3. Government campaign APIs

### CRUD and workflow

| Method | Endpoint | Capability | Purpose |
|---|---|---|---|
| `GET` | `/campaigns` | `campaigns.read` | List visible campaigns |
| `GET` | `/campaigns/:id` | `campaigns.read` | Campaign detail, media, targeting, delivery summary |
| `POST` | `/campaigns` | `campaigns.create` | Create government PSA campaign |
| `PATCH` / `PUT` | `/campaigns/:id` | `campaigns.update` | Update a non-live campaign |
| `DELETE` | `/campaigns/:id` | `campaigns.delete` | Delete a draft campaign |
| `POST` | `/campaigns/:id/submit` | `campaigns.submit` | Submit draft for approval |
| `POST` | `/campaigns/:id/start` | `campaigns.run` | Start eligible campaign |
| `POST` | `/campaigns/:id/stop` | `campaigns.run` | Pause campaign |
| `POST` | `/campaigns/:id/pause` | `campaigns.run` | Alias of stop |
| `POST` | `/campaigns/:id/end` | `campaigns.run` | End campaign |
| `POST` | `/campaigns/:id/complete` | `campaigns.run` | Alias of end |

`POST /campaigns/:id/approve`, `/reject`, and `/verify` are **Super Admin-only**.

### Analytics, tracking, and supporting APIs

| Method | Endpoint | Capability | Purpose |
|---|---|---|---|
| `GET` | `/campaigns/analytics` | `campaigns.analytics` | Aggregate analytics |
| `GET` | `/campaigns/analytics/overview` | `campaigns.analytics` | Analytics overview alias |
| `GET` | `/campaigns/:id/analytics` | `campaigns.analytics` | Single campaign analytics |
| `GET` | `/government/analytics` | `campaigns.analytics` | Government dashboard analytics |
| `GET` | `/campaigns/tracking/live` | `tracking.read` | Live tracking |
| `GET` | `/campaigns/tracking/routes` | `tracking.read` | Tracking routes |
| `GET` | `/campaigns/fleet-options` | `campaigns.read` | Available fleet choices |
| `GET` | `/campaigns/mqtt-status` | `campaigns.read` | Delivery/MQTT status |
| `GET` | `/campaigns/:id/locations` | `campaigns.read` | Current vehicle states for saved geofence campaign |

## 4. Geofence campaigns

A geofence campaign plays on compatible buses only while fresh GPS data places the bus inside at least one selected circle and the campaign is inside its schedule.

### Geofence object

```json
{
  "label": "Vijay Nagar, Indore",
  "address": "Vijay Nagar, Indore, Madhya Pradesh",
  "latitude": 22.7533,
  "longitude": 75.8937,
  "radius_m": 10000
}
```

Rules:

- `delivery_mode: "geofence"` requires at least one geofence.
- Latitude range: `-90` to `90`; longitude: `-180` to `180`.
- `radius_m` range: `100` to `50000` metres. Convert kilometres in the UI to metres for the API.
- `label` is optional (maximum 200 chars); `address` is optional (maximum 500 chars).
- Overlapping locations in the **same campaign** are allowed. They form one combined eligible area and do not play the campaign twice.
- Targeting mode cannot be changed between `inventory` and `geofence` after creation. Create a new campaign instead.

### Preview current eligible buses

`POST /campaigns/targeting/preview` — capability: `campaigns.read`

```json
{
  "delivery_mode": "geofence",
  "geofences": [{
    "label": "Indore",
    "latitude": 22.7196,
    "longitude": 75.8577,
    "radius_m": 10000
  }]
}
```

When editing, also send `"campaign_id": 125` so saved inventory scope is used. Response data contains:

```json
{
  "eligible_devices": 24,
  "supported_devices": 20,
  "inside_vehicles": 7,
  "vehicles": [{
    "vehicle_id": 41,
    "edge_device_id": 18,
    "bus_number": "MP09-AB-1234",
    "supported": true,
    "state": "inside",
    "distance_m": 2450,
    "lat": 22.735,
    "lng": 75.88,
    "recorded_at": "2026-11-30T08:30:00.000Z"
  }],
  "as_of": "2026-11-30T08:30:05.000Z"
}
```

Vehicle state can be `inside`, `outside`, or `gps_unavailable`. Preview is based on current GPS and is not guaranteed reach; buses entering later can join automatically.

### Check location + date + time availability

`POST /campaigns/targeting/availability` — capability: `campaigns.read`

```json
{
  "campaign_id": 125,
  "delivery_mode": "geofence",
  "geofences": [{
    "label": "Indore",
    "latitude": 22.7196,
    "longitude": 75.8577,
    "radius_m": 10000
  }],
  "start_date": "2026-12-05",
  "end_date": "2026-12-20",
  "broadcast_start_time": "09:00",
  "broadcast_end_time": "18:00",
  "active_days": ["Mon", "Tue", "Wed", "Thu", "Fri"]
}
```

For a new campaign omit `campaign_id`. For an edit send it so the campaign does not conflict with itself.

Available:

```json
{
  "success": true,
  "data": { "conflict": false, "message": "Area and schedule are available." }
}
```

Conflict:

```json
{
  "success": true,
  "data": {
    "conflict": true,
    "message": "Broadcast area and schedule conflict with campaign CMP-XXXX. Choose a different area or time."
  }
}
```

The client must inspect `data.conflict`; an expected availability conflict is returned inside an HTTP-success response.

Conflict requires overlapping:

- circles (centre distance is less than or equal to the sum of radii),
- date ranges,
- daily broadcast times,
- at least one active weekday, and
- organization/fleet inventory scope.

The backend checks again at create/update/submission/approval boundaries as applicable. Availability is a preview, not a permanent reservation. Government campaigns do not automatically override advertiser campaigns.

### Create government geofence campaign

`POST /campaigns`

```json
{
  "owner_type": "government",
  "government_agency_id": 12,
  "type": "government_psa",
  "title": "Road Safety Awareness",
  "description": "Public road safety campaign for Indore.",
  "delivery_mode": "geofence",
  "geofences": [
    {
      "label": "Indore Central",
      "latitude": 22.7196,
      "longitude": 75.8577,
      "radius_m": 10000
    },
    {
      "label": "Vijay Nagar",
      "latitude": 22.7533,
      "longitude": 75.8937,
      "radius_m": 3000
    }
  ],
  "start_date": "2026-12-05",
  "end_date": "2026-12-20",
  "broadcast_start_time": "09:00",
  "broadcast_end_time": "18:00",
  "active_days": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "duration_per_play_sec": 15,
  "priority": "normal",
  "status": "draft",
  "media": [{
    "file_url": "https://cdn.example.com/road-safety.mp4",
    "media_type": "video",
    "duration_sec": 15,
    "sequence_order": 1,
    "is_enabled": true
  }]
}
```

Important:

- Do not send route/fleet `targets` for a geofence campaign; eligible inventory is derived from authenticated scope.
- Media must be a downloadable `image`, `video`, or `pdf`. YouTube/streaming links are rejected.
- A valid schedule requires start/end dates and daily start/end times; maximum date span is 365 days.
- Start time must be earlier than end time.
- Active days use `Sun`, `Mon`, `Tue`, `Wed`, `Thu`, `Fri`, `Sat`.
- Emergency override behavior must use `/emergency-broadcasts`, not a high-priority normal campaign.

### Update geofence campaign

`PATCH /campaigns/:id`

Send only changed fields. If `geofences` is sent, send the complete desired array. Live and completed campaigns cannot be modified.

```json
{
  "geofences": [{
    "label": "Indore Updated Area",
    "latitude": 22.7196,
    "longitude": 75.8577,
    "radius_m": 12000
  }],
  "broadcast_start_time": "10:00",
  "broadcast_end_time": "17:00"
}
```

## 5. Inventory slot availability

`GET /campaigns/slots/availability` checks exclusive route/vehicle/screen booking windows. It is separate from geofencing. Use `POST /campaigns/targeting/availability` for location-based campaigns.

## 6. Emergency broadcast APIs

Emergency broadcasts are separate from campaigns and can interrupt normal playback after Super Admin approval.

| Method | Endpoint | Access | Purpose |
|---|---|---|---|
| `GET` | `/emergency-broadcasts` | `emergency.read` | List broadcasts |
| `GET` | `/emergency-broadcasts/:id` | `emergency.read` | Broadcast detail and delivery |
| `POST` | `/emergency-broadcasts/targeting/preview` | `emergency.create` | Preview emergency geofence targeting |
| `POST` | `/emergency-broadcasts` | `emergency.create` | Create/submit broadcast |
| `PATCH` / `PUT` | `/emergency-broadcasts/:id` | `emergency.update` | Update broadcast |
| `POST` | `/emergency-broadcasts/:id/revoke` | `emergency.revoke` | Revoke active override |
| `DELETE` | `/emergency-broadcasts/:id` | `emergency.delete` | Delete eligible broadcast |
| `POST` | `/emergency-broadcasts/:id/approve` | Super Admin only | Approve and make live |
| `POST` | `/emergency-broadcasts/:id/reject` | Super Admin only | Reject request |

Emergency targeting uses `targetScope: "all"` with no geofences, or `targetScope: "geofence"` with 1–50 geofences. Geofence coordinate/radius limits are the same as campaign geofences.

## 7. Government agency APIs

| Method | Endpoint | Access | Purpose |
|---|---|---|---|
| `GET` | `/government/meta/options` | Authenticated | All dropdown options |
| `GET` | `/government/department-categories` | Authenticated | Department categories |
| `GET` | `/government/jurisdictions` | Authenticated | Jurisdictions |
| `GET` | `/government/clearance-levels` | Authenticated | Clearance levels |
| `GET` | `/government` | `campaigns.read` | List visible agencies |
| `GET` | `/government/:id` | `campaigns.read` | Agency profile |

Agency create, update, status, and delete routes are **Super Admin-only**.

## 8. Recommended app flow

1. Load metadata and signed-in agency context.
2. Select `inventory` or `geofence` before creation.
3. For geofence, collect coordinates and convert UI kilometres to `radius_m`.
4. Call `/campaigns/targeting/preview`.
5. Call `/campaigns/targeting/availability` with the complete area and schedule.
6. If `data.conflict` is true, change area or schedule.
7. Create as `draft` with `owner_type: "government"` and `type: "government_psa"`.
8. Submit using `/campaigns/:id/submit`.
9. Show `pending_approval` until Super Admin acts.
10. Monitor campaign detail, `/campaigns/:id/locations`, and analytics.

```text
draft -> pending_approval -> approved -> live -> paused -> live -> completed
                          \-> rejected
```

Payment/clearance and auto-scheduling can affect transitions. Always render the API-returned status; do not calculate it locally.

## 9. Related docs

- [App Developer Guide](../APP_DEVELOPER_GUIDE.md)
- [Complete API Reference](../API_REFERENCE.md)
- [Realtime and GPS](../REALTIME_AND_GPS.md)
