import React, { useEffect, useMemo, useRef, useState } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import toast from 'react-hot-toast';
import { useCampaignTargeting } from '../../hooks/useCampaignTargeting';
import { useTranslation } from '../../hooks/useTranslation';
import Pagination from '../ui/Pagination';

const emptyFence = () => ({ latitude: null, longitude: null, radius_m: 2000, label: '', address: '' });
export const validGeofence = (f) => !!f && f.latitude !== null && f.longitude !== null && f.latitude !== '' && f.longitude !== '' &&
  Number.isFinite(Number(f.latitude)) && Number.isFinite(Number(f.longitude)) && Math.abs(Number(f.latitude)) <= 90 &&
  Math.abs(Number(f.longitude)) <= 180 && Number(f.radius_m) >= 100 && Number(f.radius_m) <= 50000;

export function CampaignGeofenceSummary({ campaign, compact = false }) {
  const { t } = useTranslation();
  if (campaign?.delivery_mode !== 'geofence') return null;
  const fences = Array.isArray(campaign.geofences) ? campaign.geofences : [];
  const name = (f, i) => f?.label || (t('geofence.selected', 'Selected location') + ' ' + (i + 1));
  if (compact) return <span className="inline-flex flex-col rounded-lg bg-blue-50 px-2 py-1 text-xs text-blue-800 dark:bg-blue-950 dark:text-blue-200"><strong>{fences.length ? name(fences[0], 0) : t('geofence.no_locations', 'No locations')}</strong><span>{fences.length > 1 ? (fences.length + ' ' + t('geofence.locations', 'locations')) : (Number(fences[0]?.radius_m || 0) / 1000 + ' km')} · {t('geofence.title', 'Location & Geofencing')}</span></span>;
  const delivery = campaign.delivery_summary;
  return <div className="rounded-xl border border-blue-200 bg-blue-50 p-3 text-sm text-slate-800 dark:border-blue-900 dark:bg-zinc-900 dark:text-zinc-100">
    <p className="font-bold">{t('geofence.title', 'Location & Geofencing')} {fences.length > 1 && '(' + fences.length + ')'}</p>
    {fences.map((f, i) => <p key={String(f.latitude) + '-' + String(f.longitude) + '-' + i}>{name(f, i)} · {Number(f.radius_m || 0) / 1000} km</p>)}
    {!fences.length && <p>{t('geofence.no_locations', 'No locations selected')}</p>}
    {delivery && <p className="mt-2 text-xs">{t('geofence.ready', 'Ready devices')}: {delivery.ready_devices} · {t('geofence.inside', 'Buses inside')}: {delivery.inside_vehicles} · {t('geofence.playing', 'Playing devices')}: {delivery.playing_devices}</p>}
  </div>;
}

// value remains supported for legacy single-location callers; creation uses values.
export function CampaignGeofence({ value, values, onChange, readOnly = false, campaignId }) {
  const { t } = useTranslation();
  const { searchLocation, previewTargeting, loadLocations } = useCampaignTargeting();
  const multiple = values !== undefined;
  const fences = useMemo(() => Array.isArray(values) ? values : (value ? [value] : []), [values, value]);
  const [activeIndex, setActiveIndex] = useState(0);
  const active = fences[activeIndex] || emptyFence();
  const host = useRef(null), mapRef = useRef(null), fenceLayers = useRef(null), busLayer = useRef(null);
  const changeRef = useRef(onChange), fencesRef = useRef(fences), activeRef = useRef(activeIndex);
  changeRef.current = onChange; fencesRef.current = fences; activeRef.current = activeIndex;
  const [query, setQuery] = useState(''), [places, setPlaces] = useState([]), [busy, setBusy] = useState(false);
  const [coverage, setCoverage] = useState(null), [page, setPage] = useState(1);
  const valid = fences.length > 0 && fences.every(validGeofence);
  const emit = (next) => changeRef.current?.(multiple ? next : (next[0] || emptyFence()));
  const updateActive = (patch) => {
    const current = fencesRef.current, index = Math.min(activeRef.current, current.length), next = [...current];
    next[index] = { ...(next[index] || emptyFence()), ...patch }; emit(next); setActiveIndex(index);
  };
  const addLocation = () => {
    const next = [...fences, emptyFence()]; emit(next); setActiveIndex(next.length - 1); setQuery(''); setPlaces([]);
  };
  const removeLocation = (index) => {
    const next = fences.filter((_, i) => i !== index);
    emit(next);
    setActiveIndex(Math.max(0, Math.min(activeIndex - (index < activeIndex ? 1 : 0), next.length - 1)));
  };

  useEffect(() => { if (activeIndex >= fences.length && fences.length) setActiveIndex(fences.length - 1); }, [activeIndex, fences.length]);
  useEffect(() => {
    if (!host.current) return undefined;
    const map = L.map(host.current).setView([22.7, 78.5], 5);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors', maxZoom: 19,
    }).addTo(map);
    mapRef.current = map; fenceLayers.current = L.layerGroup().addTo(map); busLayer.current = L.layerGroup().addTo(map);
    if (!readOnly) map.on('click', ({ latlng }) => updateActive({ label: t('geofence.selected', 'Selected location'), address: '', latitude: +latlng.lat.toFixed(7), longitude: +latlng.lng.toFixed(7), radius_m: fencesRef.current[activeRef.current]?.radius_m || 2000 }));
    return () => { map.remove(); mapRef.current = null; fenceLayers.current = null; busLayer.current = null; };
  }, [readOnly, t]);
  useEffect(() => {
    const map = mapRef.current, layers = fenceLayers.current;
    if (!map || !layers) return;
    layers.clearLayers(); const bounds = []; let selectedBounds;
    fences.forEach((fence, index) => {
      if (!validGeofence(fence)) return;
      const latlng = [Number(fence.latitude), Number(fence.longitude)], selected = index === activeIndex;
      const circle = L.circle(latlng, { radius: Number(fence.radius_m), color: selected ? '#2563eb' : '#64748b', weight: selected ? 3 : 2, fillOpacity: selected ? 0.14 : 0.08 }).addTo(layers);
      const marker = L.marker(latlng, { draggable: !readOnly && selected, icon: L.divIcon({ className: '', html: '<span style="display:block;width:18px;height:18px;border:3px solid white;border-radius:50%;background:' + (selected ? '#2563eb' : '#64748b') + ';box-shadow:0 1px 6px #334155"></span>' }) }).addTo(layers);
      const tooltip = document.createElement('span');
      tooltip.textContent = fence.label || (t('geofence.selected', 'Selected location') + ' ' + (index + 1));
      marker.bindTooltip(tooltip);
      marker.on('click', () => setActiveIndex(index));
      if (!readOnly && selected) marker.on('dragend', () => { const p = marker.getLatLng(); updateActive({ label: t('geofence.selected', 'Selected location'), address: '', latitude: +p.lat.toFixed(7), longitude: +p.lng.toFixed(7) }); });
      bounds.push(circle.getBounds());
      if (selected) selectedBounds = circle.getBounds();
    });
    if (selectedBounds && !readOnly) map.fitBounds(selectedBounds, { padding: [30, 30], maxZoom: 16 });
    else if (bounds.length) map.fitBounds(L.featureGroup(bounds.map((b) => L.rectangle(b))).getBounds(), { padding: [30, 30], maxZoom: 16 });
  }, [fences, activeIndex, readOnly, t]);
  useEffect(() => {
    let cancelled = false;
    if (query.trim().length < 3 || readOnly) { setPlaces([]); setBusy(false); return undefined; }
    const timer = setTimeout(() => { setBusy(true); searchLocation(query.trim()).then((rows) => { if (!cancelled) setPlaces(rows.slice(0, 8)); }).catch((e) => { if (!cancelled) toast.error(e?.message || t('geofence.search_error', 'Location search unavailable. Choose a point on the map.')); }).finally(() => { if (!cancelled) setBusy(false); }); }, 450);
    return () => { cancelled = true; clearTimeout(timer); };
  }, [query, searchLocation, readOnly, t]);
  useEffect(() => {
    let cancelled = false; setCoverage(null); setPage(1); if (!valid) return undefined;
    const refresh = () => {
      if (document.hidden) return;
      const task = readOnly && campaignId ? loadLocations(campaignId) : previewTargeting({ geofences: fencesRef.current, campaign_id: campaignId });
      task.then((data) => { if (!cancelled) setCoverage(data); }).catch(() => { if (!cancelled) setCoverage(null); });
    };
    const initial = setTimeout(refresh, 700), interval = setInterval(refresh, 15000);
    return () => { cancelled = true; clearTimeout(initial); clearInterval(interval); };
  }, [valid, fences, campaignId, readOnly, previewTargeting, loadLocations]);
  useEffect(() => {
    busLayer.current?.clearLayers();
    for (const bus of coverage?.vehicles || []) if (bus.lat != null && bus.lng != null && Date.now() - Date.parse(bus.recorded_at) <= 15000) L.circleMarker([bus.lat, bus.lng], { radius: 5, color: bus.state === 'inside' ? '#16a34a' : '#64748b' }).bindTooltip(String(bus.bus_number || bus.vehicle_id)).addTo(busLayer.current);
  }, [coverage]);
  const input = 'w-full rounded-lg border border-slate-300 bg-white p-2.5 dark:border-zinc-700 dark:bg-zinc-900 dark:text-white';
  return <div className="space-y-4 text-slate-800 dark:text-zinc-100">
    <div><h3 className="text-xl font-bold">{t('geofence.title', 'Location & Geofencing')}</h3><p className="mt-1 text-sm text-slate-500 dark:text-zinc-400">{t('geofence.simple_help', 'Search or tap the map, set a radius, then add more locations.')}</p></div>
    {!readOnly && <>
      <label className="block text-sm font-medium">{t('geofence.search', 'Search a location')}<input className={input + ' mt-1 shadow-sm'} value={query} onChange={(e) => setQuery(e.target.value)} placeholder={t('geofence.search_placeholder', 'Search an address, landmark or area')} /></label>
      {busy && <p className="text-sm">{t('common.loading', 'Loading...')}</p>}
      {places.length > 0 && <div className="rounded-lg border dark:border-zinc-700">{places.map((place, i) => <button type="button" key={place.id || i} className="block w-full p-3 text-left hover:bg-blue-50 dark:hover:bg-zinc-800" onClick={() => { if (place.location?.latitude == null || place.location?.longitude == null) return; updateActive({ label: place.displayName?.text || place.formattedAddress, address: place.formattedAddress || '', latitude: place.location.latitude, longitude: place.location.longitude, radius_m: active.radius_m || 2000 }); setQuery(''); setPlaces([]); }}>{place.displayName?.text} <span className="text-xs text-slate-500">{place.formattedAddress}</span></button>)}</div>}
    </>}
    <div ref={host} className="isolate h-80 overflow-hidden rounded-2xl border border-slate-200 shadow-sm dark:border-zinc-700 sm:h-96" aria-label="Campaign geofence map" />
    {!readOnly && <>
      <div className="flex flex-wrap items-end justify-between gap-3 rounded-2xl border border-slate-200 bg-slate-50 p-4 dark:border-zinc-700 dark:bg-zinc-900">
        <label className="w-40 text-sm font-medium">{t('geofence.radius', 'Radius (km)')}<input aria-label="Radius (km)" type="number" step="0.1" min="0.1" max="50" className={input + ' mt-1'} value={active.radius_m == null ? '' : active.radius_m / 1000} onChange={(e) => updateActive({ radius_m: e.target.value === '' ? null : Number(e.target.value) * 1000 })} /></label>
        <button type="button" className="rounded-xl bg-blue-600 px-4 py-2.5 text-sm font-semibold text-white shadow-sm hover:bg-blue-700" onClick={addLocation}>+ {t('geofence.add_location', 'Add location')}</button>
      </div>
      <details className="text-sm text-slate-500"><summary className="cursor-pointer">{t('geofence.coordinates', 'Enter coordinates')}</summary><div className="mt-2 grid gap-3 sm:grid-cols-2"><label>{t('geofence.latitude', 'Latitude')}<input aria-label="Latitude" type="number" step="any" min="-90" max="90" className={input} value={active.latitude ?? ''} onChange={(e) => updateActive({ label: t('geofence.selected', 'Selected location'), address: '', latitude: e.target.value === '' ? null : Number(e.target.value) })} /></label><label>{t('geofence.longitude', 'Longitude')}<input aria-label="Longitude" type="number" step="any" min="-180" max="180" className={input} value={active.longitude ?? ''} onChange={(e) => updateActive({ label: t('geofence.selected', 'Selected location'), address: '', longitude: e.target.value === '' ? null : Number(e.target.value) })} /></label></div></details>
      <div><p className="mb-2 text-sm font-semibold">{t('geofence.locations', 'Campaign locations')} ({fences.length})</p>{fences.length === 0 ? <p className="text-sm text-slate-500">{t('geofence.no_locations', 'No locations selected')}</p> : <div className="max-h-64 space-y-2 overflow-y-auto">{fences.map((fence, index) => <div key={index} className={'flex items-center justify-between gap-3 rounded-xl border p-3 ' + (index === activeIndex ? 'border-blue-400 bg-blue-50 dark:bg-blue-950/30' : 'border-slate-200 dark:border-zinc-700')}><button type="button" className="min-w-0 flex-1 text-left" onClick={() => setActiveIndex(index)}><span className="block truncate text-sm font-semibold">{fence.label || (t('geofence.selected', 'Selected location') + ' ' + (index + 1))}</span><span className="text-xs text-slate-500">{validGeofence(fence) ? (Number(fence.radius_m) / 1000 + ' km') : t('geofence.complete_location', 'Choose a point and radius')}</span></button><button type="button" className="rounded-lg px-2 py-1 text-sm text-red-600 hover:bg-red-50" onClick={() => removeLocation(index)} aria-label={t('common.remove', 'Remove') + ' ' + (index + 1)}>{t('common.remove', 'Remove')}</button></div>)}</div>}</div>
    </>}
    {readOnly && valid && <CampaignGeofenceSummary campaign={{ delivery_mode: 'geofence', geofences: fences }} />}
    {coverage && <div className="space-y-2 text-sm"><p>{t('geofence.eligible', 'Eligible devices')}: {coverage.eligible_devices} · {t('geofence.supported', 'Geofence-ready firmware')}: {coverage.supported_devices} · {t('geofence.inside', 'Buses inside')}: {coverage.inside_vehicles}</p><p className="text-xs text-slate-500">{t('geofence.preview_note', 'Current GPS preview only. Buses entering later join automatically; this is not guaranteed reach.')}</p>{(coverage.vehicles || []).slice((page - 1) * 10, page * 10).map((bus) => <div key={bus.edge_device_id} className="flex justify-between border-b py-2 dark:border-zinc-700"><span>{bus.bus_number || bus.vehicle_id}</span><span>{!bus.supported ? t('geofence.upgrade', 'Edge update required') : t('geofence.' + bus.state, bus.state.replaceAll('_', ' '))}</span></div>)}<Pagination currentPage={page} totalPages={Math.max(1, Math.ceil((coverage.vehicles?.length || 0) / 10))} totalItems={coverage.vehicles?.length || 0} pageSize={10} onPageChange={setPage} /></div>}
  </div>;
}
