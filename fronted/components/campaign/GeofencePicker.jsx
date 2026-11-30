// eslint-disable-next-line no-unused-vars
import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { validGeofence } from '../../utils/geofence';

const blankFence = () => ({
  label: 'Selected location',
  address: '',
  latitude: null,
  longitude: null,
  radius_m: 2000,
});

/** Generic map picker. It owns no campaign API or delivery assumptions. */
export function GeofencePicker({ values = [], onChange, ariaLabel = 'Geofence map' }) {
  const fences = useMemo(() => (Array.isArray(values) ? values : []), [values]);
  const [active, setActive] = useState(0);
  const [query, setQuery] = useState('');
  const [places, setPlaces] = useState([]);
  const [radiusText, setRadiusText] = useState(() => String(Number((fences[0] || blankFence()).radius_m || 2000) / 1000));
  const [radiusError, setRadiusError] = useState('');

  const host = useRef(null);
  const mapRef = useRef(null);
  const layersRef = useRef(null);
  const stateRef = useRef({ fences, active, onChange });

  useEffect(() => {
    stateRef.current = { fences, active, onChange };
  }, [fences, active, onChange]);

  const updateActiveFence = useCallback((patch) => {
    const { fences: curFences, active: curActive, onChange: emit } = stateRef.current;
    const next = [...curFences];
    next[curActive] = { ...(next[curActive] || blankFence()), ...patch };
    emit(next);
  }, []);

  const selectFence = useCallback((index, sourceList = stateRef.current.fences) => {
    const target = sourceList[index] || blankFence();
    setActive(index);
    setRadiusText(String(Number(target.radius_m || 2000) / 1000));
    setRadiusError('');
  }, []);

  // Initialize Leaflet map once
  useEffect(() => {
    if (!host.current) return undefined;
    const map = L.map(host.current).setView([22.7, 78.5], 5);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19 }).addTo(map);
    const group = L.layerGroup().addTo(map);
    map.on('click', ({ latlng }) => {
      updateActiveFence({
        latitude: +latlng.lat.toFixed(7),
        longitude: +latlng.lng.toFixed(7),
      });
    });
    mapRef.current = map;
    layersRef.current = group;
    return () => {
      map.remove();
      mapRef.current = null;
      layersRef.current = null;
    };
  }, [updateActiveFence]);

  // Sync circles & markers onto map
  useEffect(() => {
    if (!layersRef.current || !mapRef.current) return;
    layersRef.current.clearLayers();
    const bounds = [];
    fences.forEach((item, i) => {
      if (!validGeofence(item)) return;
      const point = [Number(item.latitude), Number(item.longitude)];
      const selected = i === active;
      const circle = L.circle(point, {
        radius: Number(item.radius_m),
        color: selected ? '#dc2626' : '#64748b',
        fillOpacity: 0.12,
      }).addTo(layersRef.current);
      const marker = L.marker(point, { draggable: selected }).addTo(layersRef.current);
      marker.on('click', () => selectFence(i));
      marker.on('dragend', () => {
        const pos = marker.getLatLng();
        updateActiveFence({
          latitude: +pos.lat.toFixed(7),
          longitude: +pos.lng.toFixed(7),
        });
      });
      bounds.push(circle.getBounds());
    });
    if (bounds.length) {
      mapRef.current.fitBounds(
        L.featureGroup(bounds.map((b) => L.rectangle(b))).getBounds(),
        { padding: [24, 24], maxZoom: 15 }
      );
    }
  }, [fences, active, selectFence, updateActiveFence]);

  // Debounced Nominatim location search
  useEffect(() => {
    const q = query.trim();
    if (q.length < 3) return undefined;
    const timer = setTimeout(() => {
      fetch(`https://nominatim.openstreetmap.org/search?format=jsonv2&limit=5&q=${encodeURIComponent(q)}`)
        .then((r) => (r.ok ? r.json() : []))
        .then(setPlaces)
        .catch(() => setPlaces([]));
    }, 400);
    return () => clearTimeout(timer);
  }, [query]);

  const f = fences[active] || blankFence();
  const visiblePlaces = query.trim().length >= 3 ? places : [];

  const commitRadius = () => {
    const km = Number(radiusText);
    if (!/^\d+(\.\d{1,3})?$/.test(radiusText.trim()) || !Number.isFinite(km) || km < 0.1 || km > 50) {
      setRadiusError('Enter a radius from 0.1 to 50 km.');
      return false;
    }
    setRadiusError('');
    updateActiveFence({ radius_m: Math.round(km * 1000) });
    return true;
  };

  return (
    <div className="space-y-3">
      <label className="block text-xs font-bold text-slate-700 dark:text-zinc-300">
        Search location
        <input
          value={query}
          onChange={(e) => {
            const val = e.target.value;
            setQuery(val);
            if (val.trim().length < 3) setPlaces([]);
          }}
          className="mt-1 w-full rounded-lg border border-slate-200 dark:border-zinc-700 p-2 bg-white dark:bg-zinc-800 text-slate-900 dark:text-white"
          placeholder="Address, landmark or area"
        />
      </label>

      {visiblePlaces.length > 0 && (
        <div className="rounded-lg border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 overflow-hidden">
          {visiblePlaces.map((p) => (
            <button
              type="button"
              key={p.place_id}
              className="block w-full p-2 text-left text-xs text-slate-700 dark:text-zinc-200 hover:bg-slate-50 dark:hover:bg-zinc-800"
              onClick={() => {
                updateActiveFence({
                  label: p.display_name.split(',')[0],
                  address: p.display_name,
                  latitude: Number(p.lat),
                  longitude: Number(p.lon),
                });
                setPlaces([]);
                setQuery('');
              }}
            >
              {p.display_name}
            </button>
          ))}
        </div>
      )}

      <div ref={host} className="h-80 overflow-hidden rounded-xl border border-slate-200 dark:border-zinc-800" aria-label={ariaLabel} />

      <div className="flex flex-wrap items-start gap-3 rounded-xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-3">
        <label className="text-xs font-bold text-slate-700 dark:text-zinc-300">
          Radius (km)
          <input
            type="text"
            inputMode="decimal"
            value={radiusText}
            onChange={(e) => {
              const nextText = e.target.value;
              setRadiusText(nextText);
              setRadiusError('');
              const km = Number(nextText);
              if (/^\d+(\.\d{1,3})?$/.test(nextText.trim()) && Number.isFinite(km) && km >= 0.1 && km <= 50) {
                updateActiveFence({ radius_m: Math.round(km * 1000) });
              }
            }}
            onBlur={commitRadius}
            aria-invalid={!!radiusError}
            className="ml-2 w-20 rounded border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-800 p-1 text-slate-900 dark:text-white"
          />
        </label>
        <button
          type="button"
          onClick={() => {
            if (!commitRadius()) return;
            const next = [...fences];
            next[active] = { ...f, radius_m: Math.round(Number(radiusText) * 1000) };
            next.push(blankFence());
            onChange(next);
            selectFence(next.length - 1, next);
          }}
          className="rounded-lg bg-red-600 hover:bg-red-700 px-3 py-1.5 text-xs font-bold text-white cursor-pointer"
        >
          Add location
        </button>
        {radiusError && <p className="w-full text-xs font-medium text-red-600">{radiusError}</p>}
      </div>

      <details className="text-slate-600 dark:text-zinc-400">
        <summary className="cursor-pointer text-xs font-medium">Enter coordinates</summary>
        <div className="mt-2 flex gap-2">
          <input
            aria-label="Latitude"
            type="number"
            value={f.latitude ?? ''}
            onChange={(e) => updateActiveFence({ latitude: e.target.value === '' ? null : Number(e.target.value) })}
            className="w-full rounded border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-800 p-2 text-xs text-slate-900 dark:text-white"
          />
          <input
            aria-label="Longitude"
            type="number"
            value={f.longitude ?? ''}
            onChange={(e) => updateActiveFence({ longitude: e.target.value === '' ? null : Number(e.target.value) })}
            className="w-full rounded border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-800 p-2 text-xs text-slate-900 dark:text-white"
          />
        </div>
      </details>

      {fences.map((item, i) => (
        <div key={i} className="flex items-center justify-between rounded-lg border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-2 text-xs text-slate-700 dark:text-zinc-200">
          <button type="button" onClick={() => selectFence(i)} className="font-medium text-left">
            {item.label || `Location ${i + 1}`} · {Number(item.radius_m || 0) / 1000} km
          </button>
          <button
            type="button"
            className="text-red-600 dark:text-red-400 font-semibold cursor-pointer"
            onClick={() => {
              const next = fences.filter((_, j) => j !== i);
              onChange(next);
              const nextActive = Math.max(0, Math.min(active - (i < active ? 1 : 0), next.length - 1));
              selectFence(nextActive, next);
            }}
          >
            Remove
          </button>
        </div>
      ))}
    </div>
  );
}
