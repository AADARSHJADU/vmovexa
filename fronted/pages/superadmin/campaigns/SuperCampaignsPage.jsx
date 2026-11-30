// eslint-disable-next-line no-unused-vars
import React, { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { useTranslation } from '../../../hooks/useTranslation';
import { useSuperCampaign } from '../../../hooks/superadmin/useSuperCampaign';
import { Pagination } from '../../../components/ui/Pagination';
import { RefreshButton } from '../../../components/ui/RefreshButton';
import { ViewModeToggle } from '../../../components/ui/ViewModeToggle';
import Breadcrumb from '../../../components/ui/Breadcrumb';
import { FleetIcons } from '../../../components/FleetIcons';

const STATUS_TABS = ['all', 'pending_approval', 'approved', 'live', 'paused', 'completed', 'rejected'];

const statusClass = (status) => {
  const s = String(status || '').toLowerCase();
  if (s === 'live') {
    return 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/40 dark:text-emerald-300 dark:border-emerald-800';
  }
  if (s === 'completed') {
    return 'bg-slate-100 text-slate-700 border-slate-300 dark:bg-zinc-800 dark:text-zinc-300 dark:border-zinc-700';
  }
  if (s === 'paused') {
    return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/40 dark:text-amber-300 dark:border-amber-800';
  }
  if (s === 'approved') {
    return 'bg-blue-50 text-blue-700 border-blue-200 dark:bg-blue-950/40 dark:text-blue-300 dark:border-blue-800';
  }
  if (s === 'rejected') {
    return 'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/40 dark:text-rose-300 dark:border-rose-800';
  }
  if (s === 'pending_approval') {
    return 'bg-purple-50 text-purple-700 border-purple-200 dark:bg-purple-950/40 dark:text-purple-300 dark:border-purple-800';
  }
  return 'bg-zinc-100 text-zinc-700 border-zinc-200 dark:bg-zinc-800 dark:text-zinc-300 dark:border-zinc-700';
};

const statusDotClass = (status) => {
  const s = String(status || '').toLowerCase();
  if (s === 'live') return 'bg-emerald-500 animate-pulse';
  if (s === 'approved') return 'bg-blue-500';
  if (s === 'paused') return 'bg-amber-500';
  if (s === 'rejected') return 'bg-rose-500';
  if (s === 'pending_approval') return 'bg-purple-500';
  return 'bg-slate-400';
};

const paymentBadgeClass = (status) => {
  const s = String(status || '').toLowerCase();
  if (s === 'paid') {
    return 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/40 dark:text-emerald-300 dark:border-emerald-800';
  }
  if (s === 'pending') {
    return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/40 dark:text-amber-300 dark:border-amber-800';
  }
  return 'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/40 dark:text-rose-300 dark:border-rose-800';
};

const getStatusLabel = (t, status) => {
  if (!status || status === 'all') return t('common.all', 'All');
  const clean = String(status).toLowerCase();
  const fallbacks = {
    pending_approval: 'Pending Approval',
    approved: 'Approved',
    live: 'Live',
    running: 'Running',
    paused: 'Paused',
    completed: 'Completed',
    rejected: 'Rejected',
    draft: 'Draft',
  };
  return t(`campaigns.status.${clean}`, fallbacks[clean] || status);
};

const getPaymentStatusLabel = (t, status) => {
  if (!status) return '—';
  const clean = String(status).toLowerCase();
  const fallbacks = {
    paid: 'Paid / cleared',
    unpaid: 'Unpaid',
    pending: 'Pending',
  };
  return t(`campaigns.payment_status.${clean}`, fallbacks[clean] || status);
};

const getScheduleStatusLabel = (t, status) => {
  if (!status) return '—';
  const clean = String(status).toLowerCase();
  const fallbacks = {
    scheduled: 'Scheduled',
    awaiting_clearance: 'Awaiting Clearance',
    running: 'Running',
    normal: 'Normal',
  };
  return t(`campaigns.schedule_status.${clean}`, fallbacks[clean] || status);
};

const formatTime12h = (timeStr) => {
  if (!timeStr) return '—';
  const clean = String(timeStr).slice(0, 5);
  const parts = clean.split(':');
  if (parts.length < 2) return timeStr;
  const h = parseInt(parts[0], 10);
  const m = parts[1];
  if (Number.isNaN(h)) return timeStr;
  const ampm = h >= 12 ? 'PM' : 'AM';
  const h12 = h % 12 || 12;
  return `${h12}:${m} ${ampm}`;
};

const formatDateShort = (dateStr) => {
  if (!dateStr) return null;
  const d = new Date(dateStr);
  if (Number.isNaN(d.getTime())) return null;
  return new Intl.DateTimeFormat('en-IN', { day: 'numeric', month: 'short' }).format(d);
};

export const SuperCampaignsPage = () => {
  const { t } = useTranslation();
  const { campaigns, campaignsPagination, loadCampaigns } = useSuperCampaign();
  const [filters, setFilters] = useState({
    search: '',
    ownerType: 'all',
    status: 'all',
    paymentStatus: 'all',
    routeId: 'all',
    fleetId: 'all',
    organizationId: 'all',
    dateFrom: '',
    dateTo: '',
    autoScheduled: 'all',
  });
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [loading, setLoading] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [viewMode, setViewMode] = useState('table'); // 'table' | 'card'
  const [showAdvancedFilters, setShowAdvancedFilters] = useState(false);

  useEffect(() => {
    const timer = setTimeout(() => {
      setLoading(true);
      loadCampaigns({
        page,
        limit,
        includeFilterOptions: true,
        ...(filters.search.trim() ? { search: filters.search.trim() } : {}),
        ...(filters.ownerType !== 'all' ? { ownerType: filters.ownerType } : {}),
        ...(filters.status !== 'all' ? { status: filters.status } : {}),
        ...(filters.paymentStatus !== 'all' ? { paymentStatus: filters.paymentStatus } : {}),
        ...(filters.routeId !== 'all' ? { routeId: filters.routeId } : {}),
        ...(filters.fleetId !== 'all' ? { fleetId: filters.fleetId } : {}),
        ...(filters.organizationId !== 'all' ? { organizationId: filters.organizationId } : {}),
        ...(filters.dateFrom ? { dateFrom: filters.dateFrom } : {}),
        ...(filters.dateTo ? { dateTo: filters.dateTo } : {}),
        ...(filters.autoScheduled !== 'all' ? { autoScheduled: filters.autoScheduled } : {}),
      }).finally(() => setLoading(false));
    }, 250);
    return () => clearTimeout(timer);
  }, [filters, page, limit, loadCampaigns, refreshKey]);

  const rows = useMemo(
    () => (Array.isArray(campaigns) ? campaigns : campaigns?.rows || []),
    [campaigns]
  );
  const meta = useMemo(
    () => campaignsPagination || campaigns?.meta || {},
    [campaignsPagination, campaigns]
  );
  const filterOptions = useMemo(
    () => campaignsPagination?.filterOptions || campaigns?.filterOptions || {},
    [campaignsPagination, campaigns]
  );

  const routes = useMemo(() => {
    if (Array.isArray(filterOptions.routes)) {
      return filterOptions.routes.map((item) => [String(item.id), item.name]);
    }
    const map = new Map();
    rows.flatMap((campaign) => campaign.targets || []).forEach((target) => {
      if (target.route_id) map.set(String(target.route_id), target.route?.name || `Route #${target.route_id}`);
    });
    return [...map.entries()];
  }, [rows, filterOptions.routes]);

  const fleets = useMemo(() => {
    if (Array.isArray(filterOptions.fleets)) {
      return filterOptions.fleets.map((item) => [String(item.id), item.name]);
    }
    const map = new Map();
    rows.flatMap((campaign) => campaign.targets || []).forEach((target) => {
      if (target.fleet_id) {
        map.set(String(target.fleet_id), target.fleet?.name || target.fleet_name || `Fleet #${target.fleet_id}`);
      }
    });
    return [...map.entries()];
  }, [rows, filterOptions.fleets]);

  const organizations = useMemo(() => {
    if (Array.isArray(filterOptions.organizations)) {
      return filterOptions.organizations.map((item) => [String(item.id), item.name]);
    }
    const map = new Map();
    rows.flatMap((campaign) => campaign.targets || []).forEach((target) => {
      if (target.organization_id) {
        map.set(String(target.organization_id), target.organization?.name || `Tenant #${target.organization_id}`);
      }
    });
    return [...map.entries()];
  }, [rows, filterOptions.organizations]);

  const pageSummary = useMemo(
    () => ({
      total: meta.total ?? rows.length,
      liveOnPage: rows.filter((c) => String(c.status).toLowerCase() === 'live').length,
      pendingOnPage: rows.filter((c) => String(c.status).toLowerCase() === 'pending_approval').length,
      paidOnPage: rows.filter((c) => String(c.payment_status).toLowerCase() === 'paid').length,
    }),
    [meta.total, rows]
  );

  const advancedFilterCount = [
    filters.routeId !== 'all',
    filters.fleetId !== 'all',
    filters.organizationId !== 'all',
    filters.autoScheduled !== 'all',
    Boolean(filters.dateFrom),
    Boolean(filters.dateTo),
  ].filter(Boolean).length;

  const hasActiveFilters = Boolean(
    filters.search.trim() ||
      filters.ownerType !== 'all' ||
      filters.status !== 'all' ||
      filters.paymentStatus !== 'all' ||
      advancedFilterCount > 0
  );

  const resetFilters = () => {
    setFilters({
      search: '',
      ownerType: 'all',
      status: 'all',
      paymentStatus: 'all',
      routeId: 'all',
      fleetId: 'all',
      organizationId: 'all',
      dateFrom: '',
      dateTo: '',
      autoScheduled: 'all',
    });
    setPage(1);
  };

  const update = (key, value) => {
    setFilters((current) => ({ ...current, [key]: value }));
    setPage(1);
  };

  const renderCampaignSubtitle = (campaign) => {
    const start = formatDateShort(campaign.start_date);
    const end = formatDateShort(campaign.end_date);
    const fenceLabel =
      campaign.delivery_mode === 'geofence' && Array.isArray(campaign.geofences) && campaign.geofences.length > 0
        ? campaign.geofences[0].label || `${campaign.geofences.length} geofence(s)`
        : null;
    return {
      dateRange: start && end ? `${start} – ${end}` : null,
      fenceLabel,
    };
  };

  return (
    <div className="w-full space-y-5 pb-12 animate-in fade-in duration-200">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-200 dark:border-zinc-800 pb-4">
        <div>
          <Breadcrumb
            items={[
              {
                label: t('common.super_admin', 'Super Admin'),
                path: '/superadmin/dashboard',
                icon: FleetIcons.Dashboard,
              },
              { label: t('superadmin.campaigns.title', 'Global Campaign Control') },
            ]}
            className="mb-2"
          />
          <h1 className="text-xl sm:text-2xl font-black text-slate-900 dark:text-white tracking-tight">
            {t('superadmin.campaigns.title', 'Global Campaign Control')}
          </h1>
          <p className="text-xs sm:text-sm text-slate-500 dark:text-zinc-400 mt-0.5">
            {t(
              'superadmin.campaigns.subtitle',
              'Advertiser and Government campaigns, automatic schedules and screen dispatch health.'
            )}
          </p>
        </div>

        <div className="flex items-center gap-2.5 w-full sm:w-auto">
          <Link
            to="/superadmin/ratings"
            className="flex-1 sm:flex-none inline-flex items-center justify-center gap-1.5 px-3.5 py-2.5 rounded-xl border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 hover:bg-slate-50 dark:hover:bg-zinc-800 text-xs font-bold text-slate-700 dark:text-zinc-200 transition-colors whitespace-nowrap"
          >
            <FleetIcons.Star className="w-4 h-4 text-amber-400" />
            <span>{t('qr.ratings_title', 'Customer Ratings')}</span>
          </Link>
          <RefreshButton onClick={() => setRefreshKey((value) => value + 1)} loading={loading} />
        </div>
      </div>

      {/* Compact Summary Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('superadmin.campaigns.matching_total', 'Matching Campaigns')}
          </span>
          <p className="text-2xl font-black text-slate-900 dark:text-white mt-1">{pageSummary.total}</p>
        </div>

        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('superadmin.campaigns.live_on_page', 'Live (Current View)')}
          </span>
          <p className="text-2xl font-black text-emerald-600 dark:text-emerald-400 mt-1">{pageSummary.liveOnPage}</p>
        </div>

        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('superadmin.campaigns.pending_on_page', 'Pending Approval (View)')}
          </span>
          <p className="text-2xl font-black text-purple-600 dark:text-purple-400 mt-1">{pageSummary.pendingOnPage}</p>
        </div>

        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('superadmin.campaigns.paid_on_page', 'Paid / Cleared (View)')}
          </span>
          <p className="text-2xl font-black text-blue-600 dark:text-blue-400 mt-1">{pageSummary.paidOnPage}</p>
        </div>
      </div>

      {/* Status Filter Tabs */}
      <div className="flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
        {STATUS_TABS.map((status) => {
          const active = filters.status === status;
          return (
            <button
              key={status}
              type="button"
              onClick={() => update('status', status)}
              className={`px-3.5 py-2 rounded-xl text-xs font-bold whitespace-nowrap transition-colors cursor-pointer border ${
                active
                  ? 'bg-blue-600 text-white border-blue-600 shadow-2xs'
                  : 'bg-white dark:bg-zinc-900 text-slate-600 dark:text-zinc-300 border-slate-200 dark:border-zinc-800 hover:bg-slate-50 dark:hover:bg-zinc-800'
              }`}
            >
              {getStatusLabel(t, status)}
            </button>
          );
        })}
      </div>

      {/* Filters & View Mode Card */}
      <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs space-y-3">
        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-3">
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5 flex-1">
            <label className="relative">
              <FleetIcons.Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400 pointer-events-none" />
              <input
                value={filters.search}
                onChange={(e) => update('search', e.target.value)}
                placeholder={t('superadmin.campaigns.search_ph', 'Search campaign or client')}
                className="w-full h-9 pl-9 pr-3 text-xs font-medium rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500"
              />
            </label>

            <select
              aria-label={t('superadmin.campaigns.th_owner', 'Owner')}
              value={filters.ownerType}
              onChange={(e) => update('ownerType', e.target.value)}
              className="w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500 cursor-pointer"
            >
              <option value="all">{t('superadmin.campaigns.all_owners', 'All owners')}</option>
              <option value="advertiser">{t('superadmin.campaigns.advertiser', 'Advertiser')}</option>
              <option value="government">{t('superadmin.campaigns.government', 'Government')}</option>
            </select>

            <select
              aria-label={t('superadmin.campaigns.th_payment', 'Payment')}
              value={filters.paymentStatus}
              onChange={(e) => update('paymentStatus', e.target.value)}
              className="w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500 cursor-pointer"
            >
              <option value="all">{t('superadmin.campaigns.all_payments', 'All payments')}</option>
              <option value="paid">{t('superadmin.campaigns.paid_cleared', 'Paid / cleared')}</option>
              <option value="unpaid">{t('superadmin.campaigns.unpaid', 'Unpaid')}</option>
              <option value="pending">{t('superadmin.campaigns.pending', 'Pending')}</option>
            </select>
          </div>

          <div className="flex items-center justify-between sm:justify-end gap-2 shrink-0">
            <button
              type="button"
              onClick={() => setShowAdvancedFilters((prev) => !prev)}
              className={`h-9 px-3 rounded-xl text-xs font-bold border transition-colors inline-flex items-center gap-1.5 cursor-pointer ${
                showAdvancedFilters || advancedFilterCount > 0
                  ? 'bg-blue-50 dark:bg-blue-950/50 text-blue-700 dark:text-blue-300 border-blue-200 dark:border-blue-800'
                  : 'bg-slate-50 dark:bg-zinc-800 text-slate-700 dark:text-zinc-200 border-slate-200 dark:border-zinc-700 hover:bg-slate-100 dark:hover:bg-zinc-700'
              }`}
            >
              <FleetIcons.Filter className="w-3.5 h-3.5" />
              <span>{t('common.more_filters', 'More Filters')}</span>
              {advancedFilterCount > 0 && (
                <span className="px-1.5 py-0.2 rounded-full bg-blue-600 text-white text-[10px]">
                  {advancedFilterCount}
                </span>
              )}
            </button>

            {hasActiveFilters && (
              <button
                type="button"
                onClick={resetFilters}
                className="h-9 inline-flex items-center gap-1 px-3 rounded-xl text-xs font-bold text-rose-600 dark:text-rose-400 hover:bg-rose-50 dark:hover:bg-rose-950/30 transition-colors cursor-pointer"
              >
                <FleetIcons.Close className="w-3.5 h-3.5" />
                <span>{t('common.clear', 'Clear')}</span>
              </button>
            )}

            <ViewModeToggle
              viewMode={viewMode}
              onViewModeChange={setViewMode}
              tableValue="table"
              cardValue="card"
            />
          </div>
        </div>

        {/* Collapsible Secondary Filters */}
        {showAdvancedFilters && (
          <div className="grid sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-2.5 pt-3 border-t border-slate-100 dark:border-zinc-800">
            <label className="text-[10px] font-bold uppercase text-slate-500 dark:text-zinc-400">
              {t('common.route', 'Route')}
              <select
                value={filters.routeId}
                onChange={(e) => update('routeId', e.target.value)}
                className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white"
              >
                <option value="all">{t('superadmin.campaigns.all_routes', 'All routes')}</option>
                {routes.map(([id, name]) => (
                  <option key={id} value={id}>
                    {name}
                  </option>
                ))}
              </select>
            </label>

            <label className="text-[10px] font-bold uppercase text-slate-500 dark:text-zinc-400">
              {t('common.fleet', 'Fleet Operator')}
              <select
                value={filters.fleetId}
                onChange={(e) => update('fleetId', e.target.value)}
                className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white"
              >
                <option value="all">{t('superadmin.campaigns.all_fleets', 'All fleet operators')}</option>
                {fleets.map(([id, name]) => (
                  <option key={id} value={id}>
                    {name}
                  </option>
                ))}
              </select>
            </label>

            <label className="text-[10px] font-bold uppercase text-slate-500 dark:text-zinc-400">
              {t('common.organization', 'Tenant')}
              <select
                value={filters.organizationId}
                onChange={(e) => update('organizationId', e.target.value)}
                className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white"
              >
                <option value="all">{t('superadmin.campaigns.all_tenants', 'All tenants')}</option>
                {organizations.map(([id, name]) => (
                  <option key={id} value={id}>
                    {name}
                  </option>
                ))}
              </select>
            </label>

            <label className="text-[10px] font-bold uppercase text-slate-500 dark:text-zinc-400">
              {t('common.schedule', 'Schedule Mode')}
              <select
                value={filters.autoScheduled}
                onChange={(e) => update('autoScheduled', e.target.value)}
                className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white"
              >
                <option value="all">{t('superadmin.campaigns.all_schedule_modes', 'All schedule modes')}</option>
                <option value="true">{t('superadmin.campaigns.automatic', 'Automatic')}</option>
                <option value="false">{t('superadmin.campaigns.manual_override', 'Manual override')}</option>
              </select>
            </label>

            <label className="text-[10px] font-bold uppercase text-slate-500 dark:text-zinc-400">
              {t('superadmin.campaigns.running_from', 'Running from')}
              <input
                type="date"
                value={filters.dateFrom}
                max={filters.dateTo || undefined}
                onChange={(e) => update('dateFrom', e.target.value)}
                className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white"
              />
            </label>

            <label className="text-[10px] font-bold uppercase text-slate-500 dark:text-zinc-400">
              {t('superadmin.campaigns.running_until', 'Running until')}
              <input
                type="date"
                value={filters.dateTo}
                min={filters.dateFrom || undefined}
                onChange={(e) => update('dateTo', e.target.value)}
                className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white"
              />
            </label>
          </div>
        )}
      </div>

      {/* Table or Card View */}
      {viewMode === 'table' ? (
        <div className="overflow-hidden rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 shadow-2xs">
          <div className="overflow-x-auto no-scrollbar">
            <table className="w-full min-w-[720px] text-left text-xs">
              <thead className="bg-slate-50 dark:bg-zinc-800/80 text-slate-500 dark:text-zinc-400 uppercase text-[11px] font-bold border-b border-slate-200 dark:border-zinc-800">
                <tr>
                  <th className="p-3.5">{t('superadmin.campaigns.th_campaign', 'Campaign')}</th>
                  <th className="p-3.5">{t('superadmin.campaigns.th_owner', 'Owner')}</th>
                  <th className="p-3.5">{t('superadmin.campaigns.th_slot_state', 'Broadcast Window')}</th>
                  <th className="p-3.5">{t('superadmin.campaigns.th_payment', 'Payment')}</th>
                  <th className="p-3.5">{t('common.status', 'Status')}</th>
                  <th className="p-3.5 text-right">{t('common.actions', 'Action')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 dark:divide-zinc-800">
                {loading &&
                  Array.from({ length: 5 }).map((_, idx) => (
                    <tr key={idx} className="animate-pulse">
                      <td colSpan="6" className="p-4">
                        <div className="h-4 bg-slate-100 dark:bg-zinc-800 rounded w-full" />
                      </td>
                    </tr>
                  ))}

                {!loading &&
                  rows.map((campaign) => {
                    const government =
                      campaign.owner_type === 'government' || campaign.type === 'government_psa';
                    const { dateRange, fenceLabel } = renderCampaignSubtitle(campaign);
                    return (
                      <tr
                        key={campaign.id}
                        className="hover:bg-slate-50 dark:hover:bg-zinc-800/50 transition-colors"
                      >
                        <td className="p-3.5">
                          <Link
                            to={`/superadmin/campaigns/${campaign.id}`}
                            className="font-bold text-sm text-slate-900 dark:text-white hover:text-blue-600 dark:hover:text-blue-400 transition-colors block"
                          >
                            {campaign.title}
                          </Link>
                          <div className="flex items-center gap-2 mt-0.5 flex-wrap text-[11px] text-slate-500 dark:text-zinc-400">
                            <span className="font-mono font-semibold">{campaign.code}</span>
                            {dateRange && <span>· {dateRange}</span>}
                            {fenceLabel && (
                              <span className="inline-flex items-center gap-1 px-1.5 py-0.5 rounded bg-blue-50 dark:bg-blue-950/50 text-blue-700 dark:text-blue-300 text-[10px] font-bold">
                                <FleetIcons.Pin className="w-3 h-3" />
                                <span>{fenceLabel}</span>
                              </span>
                            )}
                          </div>
                        </td>
                        <td className="p-3.5">
                          <span
                            className={`inline-flex px-2 py-0.5 rounded-lg text-[10px] font-bold border ${
                              government
                                ? 'bg-indigo-50 text-indigo-700 border-indigo-200 dark:bg-indigo-950/40 dark:text-indigo-300 dark:border-indigo-800'
                                : 'bg-blue-50 text-blue-700 border-blue-200 dark:bg-blue-950/40 dark:text-blue-300 dark:border-blue-800'
                            }`}
                          >
                            {government
                              ? t('superadmin.campaigns.government', 'Government')
                              : t('superadmin.campaigns.advertiser', 'Advertiser')}
                          </span>
                          <span className="block mt-1 font-medium text-slate-700 dark:text-zinc-300 truncate max-w-[180px]">
                            {campaign.agency?.name ||
                              campaign.advertiser?.name ||
                              campaign.client_company ||
                              '—'}
                          </span>
                        </td>
                        <td className="p-3.5">
                          <strong className="text-slate-900 dark:text-white block">
                            {formatTime12h(campaign.broadcast_start_time)} –{' '}
                            {formatTime12h(campaign.broadcast_end_time)}
                          </strong>
                          <span className="block text-[11px] text-slate-500 dark:text-zinc-400 mt-0.5">
                            {getScheduleStatusLabel(t, campaign.schedule_status || 'awaiting_clearance')}
                          </span>
                        </td>
                        <td className="p-3.5">
                          <span
                            className={`inline-flex px-2.5 py-0.5 rounded-full text-[10px] font-bold border ${paymentBadgeClass(
                              campaign.payment_status
                            )}`}
                          >
                            {getPaymentStatusLabel(t, campaign.payment_status)}
                          </span>
                          {campaign.budget != null && Number(campaign.budget) > 0 && (
                            <span className="block mt-1 font-mono text-[11px] font-bold text-slate-700 dark:text-zinc-300">
                              ₹{Number(campaign.budget).toLocaleString('en-IN')}
                            </span>
                          )}
                        </td>
                        <td className="p-3.5">
                          <span
                            className={`inline-flex items-center gap-1.5 px-2.5 py-1 border rounded-full text-[10px] font-bold ${statusClass(
                              campaign.status
                            )}`}
                          >
                            <span className={`w-1.5 h-1.5 rounded-full ${statusDotClass(campaign.status)}`} />
                            <span>{getStatusLabel(t, campaign.status)}</span>
                          </span>
                        </td>
                        <td className="p-3.5 text-right whitespace-nowrap">
                          <div className="inline-flex items-center gap-1.5">
                            <Link
                              to={`/superadmin/ratings?campaignId=${encodeURIComponent(campaign.id)}`}
                              title={t('qr.view_campaign_ratings', 'View customer ratings')}
                              className="p-1.5 rounded-lg border border-slate-200 dark:border-zinc-700 text-slate-600 dark:text-zinc-300 hover:bg-slate-100 dark:hover:bg-zinc-800 transition-colors"
                            >
                              <FleetIcons.Star className="w-3.5 h-3.5 text-amber-400" />
                            </Link>
                            <Link
                              to={`/superadmin/campaigns/${campaign.id}`}
                              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-blue-200 dark:border-blue-800 bg-blue-50 dark:bg-blue-950/40 hover:bg-blue-100 dark:hover:bg-blue-900/50 text-blue-700 dark:text-blue-300 font-bold text-xs transition-colors"
                            >
                              {t('common.view_details', 'View details')}
                            </Link>
                          </div>
                        </td>
                      </tr>
                    );
                  })}

                {!loading && rows.length === 0 && (
                  <tr>
                    <td colSpan="6" className="py-12 px-4 text-center">
                      <div className="w-11 h-11 rounded-2xl bg-slate-100 dark:bg-zinc-800 flex items-center justify-center mx-auto mb-3">
                        <FleetIcons.Campaigns className="w-5 h-5 text-slate-400 dark:text-zinc-500" />
                      </div>
                      <p className="text-sm font-bold text-slate-900 dark:text-white">
                        {t('superadmin.campaigns.no_campaigns_matched', 'No campaigns matched these filters.')}
                      </p>
                      {hasActiveFilters && (
                        <button
                          type="button"
                          onClick={resetFilters}
                          className="mt-2 text-xs font-bold text-blue-600 dark:text-blue-400 hover:underline cursor-pointer"
                        >
                          {t('common.clear_filters', 'Clear Filters')}
                        </button>
                      )}
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      ) : (
        /* Card View Grid */
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-3.5">
          {loading &&
            Array.from({ length: 6 }).map((_, idx) => (
              <div
                key={idx}
                className="p-4 rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 animate-pulse space-y-3"
              >
                <div className="h-4 bg-slate-100 dark:bg-zinc-800 rounded w-2/3" />
                <div className="h-3 bg-slate-100 dark:bg-zinc-800 rounded w-1/2" />
                <div className="h-8 bg-slate-100 dark:bg-zinc-800 rounded w-full" />
              </div>
            ))}

          {!loading &&
            rows.map((campaign) => {
              const government =
                campaign.owner_type === 'government' || campaign.type === 'government_psa';
              const { dateRange, fenceLabel } = renderCampaignSubtitle(campaign);
              return (
                <div
                  key={campaign.id}
                  className="p-4 rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 shadow-2xs hover:border-slate-300 dark:hover:border-zinc-700 transition-colors flex flex-col justify-between space-y-3"
                >
                  <div className="space-y-2.5">
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <Link
                          to={`/superadmin/campaigns/${campaign.id}`}
                          className="font-bold text-sm text-slate-900 dark:text-white hover:text-blue-600 dark:hover:text-blue-400 truncate block"
                        >
                          {campaign.title}
                        </Link>
                        <span className="font-mono text-[11px] text-slate-500 dark:text-zinc-400">
                          {campaign.code}
                        </span>
                      </div>

                      <span
                        className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 border rounded-full text-[10px] font-bold shrink-0 ${statusClass(
                          campaign.status
                        )}`}
                      >
                        <span className={`w-1.5 h-1.5 rounded-full ${statusDotClass(campaign.status)}`} />
                        <span>{getStatusLabel(t, campaign.status)}</span>
                      </span>
                    </div>

                    <div className="flex flex-wrap items-center gap-2 text-xs">
                      <span
                        className={`px-2 py-0.5 rounded-lg text-[10px] font-bold border ${
                          government
                            ? 'bg-indigo-50 text-indigo-700 border-indigo-200 dark:bg-indigo-950/40 dark:text-indigo-300 dark:border-indigo-800'
                            : 'bg-blue-50 text-blue-700 border-blue-200 dark:bg-blue-950/40 dark:text-blue-300 dark:border-blue-800'
                        }`}
                      >
                        {government
                          ? t('superadmin.campaigns.government', 'Government')
                          : t('superadmin.campaigns.advertiser', 'Advertiser')}
                      </span>
                      <span className="text-slate-600 dark:text-zinc-300 font-medium truncate">
                        {campaign.agency?.name ||
                          campaign.advertiser?.name ||
                          campaign.client_company ||
                          '—'}
                      </span>
                    </div>

                    <div className="grid grid-cols-2 gap-2 p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-950/60 border border-slate-100 dark:border-zinc-800 text-[11px]">
                      <div>
                        <span className="text-slate-400 dark:text-zinc-500 block text-[10px] uppercase font-bold">
                          {t('common.window', 'Window')}
                        </span>
                        <strong className="text-slate-800 dark:text-zinc-200">
                          {formatTime12h(campaign.broadcast_start_time)} –{' '}
                          {formatTime12h(campaign.broadcast_end_time)}
                        </strong>
                      </div>
                      <div>
                        <span className="text-slate-400 dark:text-zinc-500 block text-[10px] uppercase font-bold">
                          {t('superadmin.campaigns.th_payment', 'Payment')}
                        </span>
                        <span className="font-bold text-slate-800 dark:text-zinc-200">
                          {getPaymentStatusLabel(t, campaign.payment_status)}
                        </span>
                      </div>
                    </div>

                    {(dateRange || fenceLabel) && (
                      <div className="flex items-center justify-between gap-2 text-[11px] text-slate-500 dark:text-zinc-400">
                        <span>{dateRange || ''}</span>
                        {fenceLabel && (
                          <span className="inline-flex items-center gap-1 text-blue-600 dark:text-blue-400 font-semibold truncate">
                            <FleetIcons.Pin className="w-3 h-3 shrink-0" />
                            <span className="truncate">{fenceLabel}</span>
                          </span>
                        )}
                      </div>
                    )}
                  </div>

                  <div className="pt-2.5 border-t border-slate-100 dark:border-zinc-800 flex items-center justify-between gap-2">
                    <Link
                      to={`/superadmin/ratings?campaignId=${encodeURIComponent(campaign.id)}`}
                      className="inline-flex items-center gap-1 text-xs font-bold text-slate-600 dark:text-zinc-300 hover:text-blue-600 dark:hover:text-blue-400"
                    >
                      <FleetIcons.Star className="w-3.5 h-3.5 text-amber-400" />
                      <span>{t('qr.ratings_short', 'Ratings')}</span>
                    </Link>

                    <Link
                      to={`/superadmin/campaigns/${campaign.id}`}
                      className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-blue-200 dark:border-blue-800 bg-blue-50 dark:bg-blue-950/40 hover:bg-blue-100 dark:hover:bg-blue-900/50 text-blue-700 dark:text-blue-300 font-bold text-xs transition-colors"
                    >
                      {t('common.view_details', 'View details')}
                    </Link>
                  </div>
                </div>
              );
            })}

          {!loading && rows.length === 0 && (
            <div className="col-span-full py-12 px-4 text-center rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900">
              <div className="w-11 h-11 rounded-2xl bg-slate-100 dark:bg-zinc-800 flex items-center justify-center mx-auto mb-3">
                <FleetIcons.Campaigns className="w-5 h-5 text-slate-400 dark:text-zinc-500" />
              </div>
              <p className="text-sm font-bold text-slate-900 dark:text-white">
                {t('superadmin.campaigns.no_campaigns_matched', 'No campaigns matched these filters.')}
              </p>
            </div>
          )}
        </div>
      )}

      {/* Global Pagination */}
      <Pagination
        currentPage={page}
        totalPages={meta.totalPages || 1}
        onPageChange={setPage}
        totalItems={meta.total ?? rows.length}
        pageSize={limit}
        onPageSizeChange={(value) => {
          setLimit(value);
          setPage(1);
        }}
        pageSizeOptions={[10, 20, 50, 100]}
      />
    </div>
  );
};

export default SuperCampaignsPage;
