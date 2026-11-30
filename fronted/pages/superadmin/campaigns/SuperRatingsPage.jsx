// eslint-disable-next-line no-unused-vars
import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import toast from 'react-hot-toast';
import Breadcrumb from '../../../components/ui/Breadcrumb';
import { Pagination } from '../../../components/ui/Pagination';
import { RefreshButton } from '../../../components/ui/RefreshButton';
import { FleetIcons } from '../../../components/FleetIcons';
import { useTranslation } from '../../../hooks/useTranslation';
import { useSuperCampaign } from '../../../hooks/superadmin/useSuperCampaign';

const formatReviewDate = (value) => {
  if (!value) return '—';
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? '—'
    : new Intl.DateTimeFormat('en-IN', {
        day: '2-digit',
        month: 'short',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
      }).format(date);
};

const ratingValue = (value) => {
  const rating = Number(value);
  return Number.isInteger(rating) && rating >= 1 && rating <= 5 ? rating : null;
};

const scorePillClass = (score) => {
  if (score == null) {
    return 'bg-slate-100 text-slate-500 border-slate-200 dark:bg-zinc-800 dark:text-zinc-400 dark:border-zinc-700';
  }
  if (score <= 2) {
    return 'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/40 dark:text-rose-300 dark:border-rose-800';
  }
  if (score === 3) {
    return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/40 dark:text-amber-300 dark:border-amber-800';
  }
  return 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/40 dark:text-emerald-300 dark:border-emerald-800';
};

const statusBadgeClass = (status) =>
  status === 'reviewed'
    ? 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/40 dark:text-emerald-300 dark:border-emerald-800'
    : 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/40 dark:text-amber-300 dark:border-amber-800';

export const SuperRatingsPage = () => {
  const { t } = useTranslation();
  const [searchParams] = useSearchParams();
  const {
    campaigns,
    reviewsData,
    reviewsLoading,
    loadCampaigns,
    loadReviews,
    updateReviewStatus,
    fetchReviewsPage,
  } = useSuperCampaign();

  const [filters, setFilters] = useState({
    campaignId: searchParams.get('campaignId') || '',
    vehicleId: '',
    from: '',
    to: '',
    low: false,
    status: '',
  });
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(20);
  const [exporting, setExporting] = useState(false);
  const [updatingId, setUpdatingId] = useState(null);
  const [lowCount, setLowCount] = useState(null);
  const [refreshSeed, setRefreshSeed] = useState(0);

  const actionsRef = useRef({
    t,
    loadCampaigns,
    loadReviews,
    updateReviewStatus,
    fetchReviewsPage,
  });
  useEffect(() => {
    actionsRef.current = {
      t,
      loadCampaigns,
      loadReviews,
      updateReviewStatus,
      fetchReviewsPage,
    };
  });

  const buildQueryParams = useCallback(
    (p, pageLimit = limit) => ({
      ...(filters.campaignId ? { campaignId: filters.campaignId } : {}),
      ...(filters.vehicleId ? { vehicleId: filters.vehicleId } : {}),
      ...(filters.from ? { from: filters.from } : {}),
      ...(filters.to ? { to: filters.to } : {}),
      ...(filters.status ? { status: filters.status } : {}),
      ...(filters.low ? { low: 'true' } : {}),
      page: p,
      limit: pageLimit,
    }),
    [filters, limit]
  );

  // Load campaigns list for dropdown filter
  useEffect(() => {
    actionsRef.current.loadCampaigns({ limit: 100 }).catch(() => {});
  }, []);

  // Load unreviewed low-rating counter
  const refreshLowCount = useCallback(async () => {
    try {
      const res = await actionsRef.current.fetchReviewsPage({ low: 'true', status: 'new', limit: 1 });
      setLowCount(res?.count ?? 0);
    } catch {
      setLowCount(null);
    }
  }, []);

  useEffect(() => {
    refreshLowCount();
  }, [refreshLowCount, refreshSeed]);

  // Load ratings table when filters or page change
  useEffect(() => {
    let active = true;
    actionsRef.current
      .loadReviews(buildQueryParams(page, limit))
      .catch((err) => {
        if (active) {
          toast.error(err?.message || actionsRef.current.t('qr.reviews_load_error', 'Could not load ratings.'));
        }
      });
    return () => {
      active = false;
    };
  }, [page, limit, buildQueryParams, refreshSeed]);

  const campaignOptions = useMemo(() => {
    const list = Array.isArray(campaigns) ? campaigns : campaigns?.rows || [];
    const seen = new Map();
    list.forEach((c) => {
      if (c?.id != null) {
        seen.set(String(c.id), `${c.title || c.code || `Campaign #${c.id}`}${c.code ? ` (${c.code})` : ''}`);
      }
    });
    if (filters.campaignId && !seen.has(String(filters.campaignId))) {
      seen.set(String(filters.campaignId), `Campaign #${filters.campaignId}`);
    }
    return [...seen.entries()];
  }, [campaigns, filters.campaignId]);

  const reviews = useMemo(
    () => (Array.isArray(reviewsData?.reviews) ? reviewsData.reviews : []),
    [reviewsData]
  );
  const totalCount = Number(reviewsData?.count || 0);
  const activeLimit = Number(reviewsData?.limit || limit);
  const totalPages = Math.max(1, Math.ceil(totalCount / activeLimit));

  // Page summary averages (computed strictly from real returned scores)
  const averages = useMemo(() => {
    if (!reviews.length) return { driver: '—', bus: '—', service: '—' };
    const calc = (key) => {
      const vals = reviews.map((r) => ratingValue(r[key])).filter((v) => v != null);
      if (!vals.length) return '—';
      const avg = vals.reduce((sum, n) => sum + n, 0) / vals.length;
      return avg.toFixed(1);
    };
    return {
      driver: calc('driverRating'),
      bus: calc('busRating'),
      service: calc('serviceRating'),
    };
  }, [reviews]);

  const hasActiveFilters = Boolean(
    filters.campaignId ||
      filters.vehicleId ||
      filters.from ||
      filters.to ||
      filters.status ||
      filters.low
  );

  const changeFilter = (key, value) => {
    setPage(1);
    setFilters((old) => ({ ...old, [key]: value }));
  };

  const resetFilters = () => {
    setPage(1);
    setFilters({ campaignId: '', vehicleId: '', from: '', to: '', low: false, status: '' });
  };

  const handleToggleStatus = async (review) => {
    const nextStatus = review.status === 'reviewed' ? 'new' : 'reviewed';
    setUpdatingId(review.id);
    try {
      await actionsRef.current.updateReviewStatus(review.id, nextStatus);
      await refreshLowCount();
      if (filters.status && filters.status !== nextStatus) {
        await actionsRef.current.loadReviews(buildQueryParams(page, limit));
      }
      toast.success(
        nextStatus === 'reviewed'
          ? t('qr.marked_reviewed', 'Rating marked as reviewed')
          : t('qr.marked_new', 'Rating marked as new')
      );
    } catch (err) {
      toast.error(err?.message || t('qr.status_error', 'Could not update review status.'));
    } finally {
      setUpdatingId(null);
    }
  };

  const handleExportCsv = async () => {
    setExporting(true);
    try {
      const rows = [];
      let p = 1;
      let count = 0;
      do {
        const result = await actionsRef.current.fetchReviewsPage(buildQueryParams(p, 100));
        const chunk = Array.isArray(result?.reviews) ? result.reviews : [];
        rows.push(...chunk);
        count = Number(result?.count || 0);
        p += 1;
        if (!chunk.length) break;
      } while (rows.length < count);

      const fields = [
        'createdAt',
        'campaignCode',
        'campaignTitle',
        'vehicleId',
        'busNumber',
        'edgeBoxId',
        'driverName',
        'driverRating',
        'busRating',
        'serviceRating',
        'comment',
        'status',
      ];
      const cell = (v) => {
        const value = String(v ?? '');
        return `"${(/^[\s]*[=+@\-\t\r]/.test(value) ? "'" + value : value).replace(/"/g, '""')}"`;
      };
      const csv = [fields.join(','), ...rows.map((r) => fields.map((f) => cell(r[f])).join(','))].join('\r\n');
      const blob = new Blob(['\ufeff' + csv], { type: 'text/csv;charset=utf-8' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = 'campaign-ratings.csv';
      a.click();
      URL.revokeObjectURL(url);
      toast.success(t('qr.export_success', 'Ratings CSV exported'));
    } catch (err) {
      toast.error(err?.message || t('qr.export_error', 'Could not export ratings.'));
    } finally {
      setExporting(false);
    }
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
              { label: t('qr.ratings_title', 'Customer Ratings') },
            ]}
            className="mb-2"
          />
          <h1 className="text-xl sm:text-2xl font-black text-slate-900 dark:text-white tracking-tight">
            {t('qr.ratings_title', 'Customer Ratings')}
          </h1>
          <p className="text-xs sm:text-sm text-slate-500 dark:text-zinc-400 mt-0.5">
            {t('qr.ratings_description', 'Passenger feedback & bus-device ratings collected from campaign QR codes')}
          </p>
        </div>

        <div className="flex items-center gap-2.5 w-full sm:w-auto">
          <RefreshButton onClick={() => setRefreshSeed((s) => s + 1)} loading={reviewsLoading} />
          <button
            type="button"
            onClick={handleExportCsv}
            disabled={exporting || totalCount === 0}
            className="flex-1 sm:flex-none inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-xs font-bold shadow-xs transition-colors disabled:opacity-50 cursor-pointer whitespace-nowrap"
          >
            <FleetIcons.Download className="w-4 h-4" />
            <span>{exporting ? t('common.exporting', 'Exporting...') : t('common.export_csv', 'Export CSV')}</span>
          </button>
        </div>
      </div>

      {/* Low Rating Action Alert Banner */}
      {lowCount !== null && lowCount > 0 && (
        <div className="rounded-2xl border border-amber-200 dark:border-amber-900/60 bg-amber-50 dark:bg-amber-950/30 p-3.5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div className="flex items-center gap-2.5 text-xs sm:text-sm font-bold text-amber-900 dark:text-amber-200">
            <FleetIcons.Alert className="w-5 h-5 text-amber-600 dark:text-amber-400 shrink-0" />
            <span>
              {lowCount} {t('qr.unreviewed_low', 'new low ratings need review')}
            </span>
          </div>
          <button
            type="button"
            onClick={() => {
              setPage(1);
              setFilters((old) => ({ ...old, low: true, status: 'new' }));
            }}
            className="px-3.5 py-2 rounded-xl bg-amber-600 hover:bg-amber-700 text-white text-xs font-bold transition-colors cursor-pointer whitespace-nowrap w-full sm:w-auto"
          >
            {t('qr.filter_low_new', 'View Low Ratings')}
          </button>
        </div>
      )}

      {/* Summary KPI Row */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('qr.total_reviews', 'Total Reviews')}
          </span>
          <p className="text-2xl font-black text-slate-900 dark:text-white mt-1">{totalCount}</p>
        </div>

        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('qr.low_alerts', 'Low Alerts (New)')}
          </span>
          <p
            className={`text-2xl font-black mt-1 ${
              lowCount > 0 ? 'text-rose-600 dark:text-rose-400' : 'text-emerald-600 dark:text-emerald-400'
            }`}
          >
            {lowCount ?? 0}
          </p>
        </div>

        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('qr.driver_avg', 'Driver Avg')}
          </span>
          <div className="flex items-center gap-1.5 mt-1">
            <FleetIcons.Star className="w-5 h-5 text-amber-400" />
            <p className="text-2xl font-black text-slate-900 dark:text-white">{averages.driver}</p>
          </div>
        </div>

        <div className="p-4 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-2xs">
          <span className="text-[11px] font-bold uppercase tracking-wider text-slate-500 dark:text-zinc-400">
            {t('qr.bus_service_avg', 'Bus / Service Avg')}
          </span>
          <div className="flex items-center gap-2 mt-1">
            <FleetIcons.Star className="w-5 h-5 text-amber-400" />
            <p className="text-lg sm:text-xl font-black text-slate-900 dark:text-white">
              {averages.bus} <span className="text-slate-400 font-semibold">/</span> {averages.service}
            </p>
          </div>
        </div>
      </div>

      {/* Filters Card */}
      <div className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-4 shadow-2xs space-y-3">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-6 gap-3 items-end">
          <label className="text-[11px] font-bold uppercase text-slate-500 dark:text-zinc-400 lg:col-span-2">
            {t('common.campaign', 'Campaign')}
            <select
              value={filters.campaignId}
              onChange={(e) => changeFilter('campaignId', e.target.value)}
              className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
            >
              <option value="">{t('superadmin.campaigns.all_campaigns', 'All campaigns')}</option>
              {campaignOptions.map(([id, label]) => (
                <option key={id} value={id}>
                  {label}
                </option>
              ))}
            </select>
          </label>

          <label className="text-[11px] font-bold uppercase text-slate-500 dark:text-zinc-400">
            {t('qr.vehicle_id', 'Vehicle ID')}
            <input
              type="number"
              min="1"
              value={filters.vehicleId}
              onChange={(e) => changeFilter('vehicleId', e.target.value)}
              placeholder={t('qr.vehicle_id_ph', 'e.g. 1')}
              className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </label>

          <label className="text-[11px] font-bold uppercase text-slate-500 dark:text-zinc-400">
            {t('common.from', 'From')}
            <input
              type="date"
              value={filters.from}
              max={filters.to || undefined}
              onChange={(e) => changeFilter('from', e.target.value)}
              className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </label>

          <label className="text-[11px] font-bold uppercase text-slate-500 dark:text-zinc-400">
            {t('common.to', 'To')}
            <input
              type="date"
              value={filters.to}
              min={filters.from || undefined}
              onChange={(e) => changeFilter('to', e.target.value)}
              className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </label>

          <label className="text-[11px] font-bold uppercase text-slate-500 dark:text-zinc-400">
            {t('common.status', 'Status')}
            <select
              value={filters.status}
              onChange={(e) => changeFilter('status', e.target.value)}
              className="mt-1 w-full h-9 px-3 text-xs font-semibold rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800 text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500"
            >
              <option value="">{t('common.all', 'All')}</option>
              <option value="new">{t('qr.status_new', 'New')}</option>
              <option value="reviewed">{t('qr.status_reviewed', 'Reviewed')}</option>
            </select>
          </label>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3 pt-2 border-t border-slate-100 dark:border-zinc-800">
          <label className="inline-flex items-center gap-2 px-3 py-1.5 rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800/80 text-xs font-bold text-slate-700 dark:text-zinc-200 cursor-pointer select-none">
            <input
              type="checkbox"
              checked={filters.low}
              onChange={(e) => changeFilter('low', e.target.checked)}
              className="rounded border-slate-300 text-rose-600 focus:ring-rose-500"
            />
            <FleetIcons.Star className="w-3.5 h-3.5 text-rose-500" />
            <span>{t('qr.low_ratings', 'Any rating 1–2 stars')}</span>
          </label>

          {hasActiveFilters && (
            <button
              type="button"
              onClick={resetFilters}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold text-rose-600 dark:text-rose-400 hover:bg-rose-50 dark:hover:bg-rose-950/30 transition-colors cursor-pointer"
            >
              <FleetIcons.Close className="w-3.5 h-3.5" />
              <span>{t('common.clear_filters', 'Clear Filters')}</span>
            </button>
          )}
        </div>
      </div>

      {/* Ratings Table Card */}
      <div className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 overflow-hidden shadow-2xs">
        <div className="px-4 py-3 border-b border-slate-100 dark:border-zinc-800 flex items-center justify-between">
          <span className="text-xs font-bold text-slate-700 dark:text-zinc-300">
            {totalCount} {t('qr.reviews', 'reviews')}
          </span>
        </div>

        <div className="overflow-x-auto no-scrollbar">
          <table className="w-full min-w-[920px] text-left text-xs">
            <thead className="bg-slate-50 dark:bg-zinc-800/80 text-slate-500 dark:text-zinc-400 uppercase text-[11px] font-bold">
              <tr>
                <th className="p-3.5">{t('common.date', 'Date')}</th>
                <th className="p-3.5">{t('common.campaign', 'Campaign')}</th>
                <th className="p-3.5">{t('qr.bus_device', 'Bus / Device')}</th>
                <th className="p-3.5">{t('qr.driver', 'Driver')}</th>
                <th className="p-3.5">{t('qr.ratings', 'Driver / Bus / Service')}</th>
                <th className="p-3.5">{t('qr.comment', 'Comment')}</th>
                <th className="p-3.5">{t('common.status', 'Status')}</th>
                <th className="p-3.5 text-right">{t('common.actions', 'Action')}</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 dark:divide-zinc-800">
              {reviewsLoading &&
                Array.from({ length: 4 }).map((_, idx) => (
                  <tr key={idx} className="animate-pulse">
                    <td colSpan="8" className="p-4">
                      <div className="h-4 bg-slate-100 dark:bg-zinc-800 rounded w-full" />
                    </td>
                  </tr>
                ))}

              {!reviewsLoading &&
                reviews.map((r) => {
                  const dScore = ratingValue(r.driverRating);
                  const bScore = ratingValue(r.busRating);
                  const sScore = ratingValue(r.serviceRating);
                  const isReviewed = r.status === 'reviewed';
                  return (
                    <tr key={r.id} className="hover:bg-slate-50 dark:hover:bg-zinc-800/50 transition-colors">
                      <td className="p-3.5 text-slate-600 dark:text-zinc-300 whitespace-nowrap">
                        {formatReviewDate(r.createdAt || r.created_at)}
                      </td>
                      <td className="p-3.5">
                        <Link
                          to={`/superadmin/campaigns/${r.campaignId}`}
                          className="font-bold text-blue-600 dark:text-blue-400 hover:underline block"
                        >
                          {r.campaignTitle || r.campaignCode || `Campaign #${r.campaignId}`}
                        </Link>
                        {r.campaignCode && (
                          <span className="font-mono text-[11px] text-slate-400 dark:text-zinc-500">
                            {r.campaignCode}
                          </span>
                        )}
                      </td>
                      <td className="p-3.5">
                        <strong className="font-mono text-slate-900 dark:text-zinc-100 block">
                          {r.busNumber || '—'}
                        </strong>
                        <span className="font-mono text-[11px] text-slate-500 dark:text-zinc-400">
                          {r.edgeBoxId || (r.edgeDeviceId ? `Device #${r.edgeDeviceId}` : '—')}
                        </span>
                      </td>
                      <td className="p-3.5 text-slate-700 dark:text-zinc-200 font-medium">
                        {r.driverName || (r.driverId ? `Driver #${r.driverId}` : '—')}
                      </td>
                      <td className="p-3.5">
                        <div className="flex items-center gap-1.5 flex-wrap">
                          {[
                            { label: t('qr.short_driver', 'D'), score: dScore },
                            { label: t('qr.short_bus', 'B'), score: bScore },
                            { label: t('qr.short_service', 'S'), score: sScore },
                          ].map((item) => (
                            <span
                              key={item.label}
                              className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-lg border font-bold text-[11px] ${scorePillClass(
                                item.score
                              )}`}
                            >
                              <span>{item.label}:</span>
                              <span>{item.score ?? '—'}</span>
                              <FleetIcons.Star className="w-3 h-3 text-current" />
                            </span>
                          ))}
                        </div>
                      </td>
                      <td className="p-3.5 max-w-xs break-words text-slate-600 dark:text-zinc-300">
                        {r.comment || '—'}
                      </td>
                      <td className="p-3.5">
                        <span
                          className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-[10px] font-bold border ${statusBadgeClass(
                            r.status
                          )}`}
                        >
                          {isReviewed ? t('qr.status_reviewed', 'Reviewed') : t('qr.status_new', 'New')}
                        </span>
                      </td>
                      <td className="p-3.5 text-right whitespace-nowrap">
                        <button
                          type="button"
                          disabled={updatingId === r.id}
                          onClick={() => handleToggleStatus(r)}
                          className="px-3 py-1.5 rounded-lg border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-800 hover:bg-slate-100 dark:hover:bg-zinc-700 text-xs font-bold text-blue-600 dark:text-blue-400 disabled:opacity-50 cursor-pointer transition-colors"
                        >
                          {isReviewed ? t('qr.mark_new', 'Mark new') : t('qr.mark_reviewed', 'Mark reviewed')}
                        </button>
                      </td>
                    </tr>
                  );
                })}

              {!reviewsLoading && reviews.length === 0 && (
                <tr>
                  <td colSpan="8" className="py-12 px-4 text-center">
                    <div className="w-11 h-11 rounded-2xl bg-slate-100 dark:bg-zinc-800 flex items-center justify-center mx-auto mb-3">
                      <FleetIcons.Star className="w-5 h-5 text-amber-400" />
                    </div>
                    <p className="text-sm font-bold text-slate-900 dark:text-white">
                      {t('qr.no_ratings', 'No ratings found.')}
                    </p>
                    <p className="text-xs text-slate-500 dark:text-zinc-400 mt-1">
                      {hasActiveFilters
                        ? t('qr.try_clearing_filters', 'Try clearing filters to view all submitted ratings.')
                        : t('qr.no_ratings_sub', 'Customer ratings submitted via QR scan will appear here.')}
                    </p>
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Global Standard Pagination */}
      <Pagination
        currentPage={page}
        totalPages={totalPages}
        onPageChange={setPage}
        totalItems={totalCount}
        pageSize={activeLimit}
        onPageSizeChange={(val) => {
          setLimit(val);
          setPage(1);
        }}
        pageSizeOptions={[10, 20, 25, 50]}
      />
    </div>
  );
};

export default SuperRatingsPage;
