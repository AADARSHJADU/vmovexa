import { CampaignGeofenceSummary } from '../../../components/campaign/CampaignGeofence';
// eslint-disable-next-line no-unused-vars
import React, { useEffect, useMemo, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import toast from 'react-hot-toast';
import { useTranslation } from '../../../hooks/useTranslation';
import Breadcrumb from '../../../components/ui/Breadcrumb';
import { RefreshButton } from '../../../components/ui/RefreshButton';
import { useSuperCampaign } from '../../../hooks/superadmin/useSuperCampaign';
import { resolveFileUrl } from '../../../api/services/upload.service';
import { extractYouTubeId } from '../../../utils/mediaUtils';
import { FleetIcons } from '../../../components/FleetIcons';
import {
  IconVideo,
  IconDocument,
  IconImage,
  IconLink,
  IconCalendar,
  IconClock,
  IconMegaphone,
  IconScreen,
  IconPhone,
  IconCreditCard,
  IconPlay,
} from '../../../components/ui/CampaignIcons';

const formatDays = (days, defaultText = 'Every day') => {
  if (!days) return defaultText;
  if (Array.isArray(days)) return days.length > 0 ? days.join(', ') : defaultText;
  if (typeof days === 'string') {
    const trimmed = days.trim();
    if (!trimmed) return defaultText;
    try {
      const parsed = JSON.parse(trimmed);
      if (Array.isArray(parsed)) return parsed.length > 0 ? parsed.join(', ') : defaultText;
    } catch {
      // Fall back to plain trimmed string when not valid JSON.
    }
    return trimmed;
  }
  return defaultText;
};

const formatTime12h = (timeStr) => {
  if (!timeStr) return '—';
  const clean = String(timeStr).slice(0, 5);
  const parts = clean.split(':');
  if (parts.length < 2) return timeStr;
  const h = parseInt(parts[0], 10);
  const m = parts[1];
  if (isNaN(h)) return timeStr;
  const ampm = h >= 12 ? 'PM' : 'AM';
  const h12 = h % 12 || 12;
  return `${h12}:${m} ${ampm}`;
};

const formatDateNice = (dateStr) => {
  if (!dateStr) return '—';
  try {
    const d = new Date(dateStr);
    if (isNaN(d.getTime())) return dateStr;
    return new Intl.DateTimeFormat('en-IN', { day: 'numeric', month: 'short', year: 'numeric' }).format(d);
  } catch {
    return dateStr;
  }
};

const getStatusBadge = (status) => {
  const s = String(status || '').toLowerCase();
  if (s === 'live') {
    return 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/50 dark:text-emerald-300 dark:border-emerald-800';
  }
  if (s === 'completed') {
    return 'bg-slate-100 text-slate-700 border-slate-300 dark:bg-zinc-800 dark:text-zinc-300 dark:border-zinc-700';
  }
  if (s === 'paused') {
    return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/50 dark:text-amber-300 dark:border-amber-800';
  }
  if (s === 'approved') {
    return 'bg-blue-50 text-blue-700 border-blue-200 dark:bg-blue-950/50 dark:text-blue-300 dark:border-blue-800';
  }
  if (s === 'rejected') {
    return 'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/50 dark:text-rose-300 dark:border-rose-800';
  }
  return 'bg-zinc-100 text-zinc-700 border-zinc-200 dark:bg-zinc-800 dark:text-zinc-300 dark:border-zinc-700';
};

const getStatusLabel = (t, status) => {
  if (!status) return '—';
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
    active: 'Active',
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

export const SuperCampaignDetailsPage = ({ portal = 'superadmin' }) => {
  const { t } = useTranslation();
  const { id } = useParams();
  const { selectedCampaign: campaign, loadCampaign } = useSuperCampaign();
  const isAdminPortal = portal === 'admin';
  const portalHomePath = isAdminPortal ? '/admin/dashboard' : '/superadmin/dashboard';
  const campaignListPath = isAdminPortal ? '/admin/campaigns/mapping' : '/superadmin/campaigns';

  const [refreshing, setRefreshing] = useState(false);
  const [loadError, setLoadError] = useState(null);
  const [failedMediaKeys, setFailedMediaKeys] = useState({});

  useEffect(() => {
    let active = true;
    loadCampaign(id)
      .then(() => {
        if (active) setLoadError(null);
      })
      .catch((err) => {
        if (active) setLoadError(err?.message || t('superadmin.campaign_details.load_error', 'Could not load campaign details.'));
      });
    return () => {
      active = false;
    };
  }, [id, loadCampaign, t]);

  const handleRefresh = async () => {
    setRefreshing(true);
    try {
      await loadCampaign(id);
      setLoadError(null);
      toast.success(t('superadmin.campaign_details.refreshed', 'Campaign details refreshed'));
    } catch (err) {
      toast.error(err?.message || t('superadmin.campaign_details.refresh_error', 'Failed to refresh campaign details'));
    } finally {
      setRefreshing(false);
    }
  };

  const scheduleMetrics = useMemo(() => {
    if (!campaign) return null;
    const startStr = campaign.start_date || '';
    const endStr = campaign.end_date || '';
    let durationDays = Number(campaign.duration_days) || 1;
    if (!campaign.duration_days && startStr && endStr) {
      try {
        const d1 = new Date(startStr);
        const d2 = new Date(endStr);
        const diff = Math.round((d2 - d1) / (1000 * 60 * 60 * 24)) + 1;
        if (diff > 0) durationDays = diff;
      } catch {
        // Keep fallback 1 day duration when date parsing fails.
      }
    }

    const startTimeRaw = String(campaign.broadcast_start_time || '08:00:00').slice(0, 5);
    const endTimeRaw = String(campaign.broadcast_end_time || '22:00:00').slice(0, 5);
    const startParts = startTimeRaw.split(':').map((v) => parseInt(v, 10) || 0);
    const endParts = endTimeRaw.split(':').map((v) => parseInt(v, 10) || 0);
    const startMinutes = (startParts[0] || 0) * 60 + (startParts[1] || 0);
    const endMinutes = (endParts[0] || 0) * 60 + (endParts[1] || 0);
    const diffMinutes = Math.max(1, endMinutes - startMinutes);
    const diffHours = (diffMinutes / 60).toFixed(1);

    const activeDaysFormatted = formatDays(campaign.active_days, t('common.every_day', 'Every day'));

    return {
      durationDays,
      startFormatted: formatDateNice(startStr),
      endFormatted: formatDateNice(endStr),
      startTimeDisplay: formatTime12h(campaign.broadcast_start_time),
      endTimeDisplay: formatTime12h(campaign.broadcast_end_time),
      startTimeRaw,
      endTimeRaw,
      diffMinutes,
      diffHours,
      startMinutes,
      activeDaysFormatted,
    };
  }, [campaign, t]);

  if (!campaign || String(campaign.id) !== String(id)) {
    if (loadError) {
      return (
        <div className="w-full space-y-5 pb-12">
          <div className="rounded-2xl border border-rose-200 dark:border-rose-900/60 bg-white dark:bg-zinc-900 p-8 text-center space-y-3 shadow-2xs">
            <div className="w-12 h-12 rounded-2xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200 dark:border-rose-800 flex items-center justify-center mx-auto">
              <FleetIcons.Info className="w-6 h-6 text-rose-600 dark:text-rose-400" />
            </div>
            <h2 className="text-base font-black text-slate-900 dark:text-white">
              {t('superadmin.campaign_details.not_found_title', 'Unable to load campaign')}
            </h2>
            <p className="text-xs sm:text-sm text-slate-500 dark:text-zinc-400 max-w-md mx-auto">
              {loadError}
            </p>
            <div className="flex flex-wrap items-center justify-center gap-2.5 pt-2">
              <Link
                to={campaignListPath}
                className="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-800 text-xs font-bold text-slate-700 dark:text-zinc-200 hover:bg-slate-50 dark:hover:bg-zinc-700 transition-colors"
              >
                <FleetIcons.ArrowLeft className="w-3.5 h-3.5" />
                <span>{isAdminPortal ? t('admin.campaign_mapping.back_to_mapping', 'Back to campaign mapping') : t('superadmin.campaign_details.back_to_campaigns', 'Back to campaigns')}</span>
              </Link>
              <RefreshButton onClick={handleRefresh} loading={refreshing} />
            </div>
          </div>
        </div>
      );
    }

    return (
      <div
        className="w-full space-y-5 pb-12 animate-pulse"
        aria-label={t('superadmin.campaign_details.loading', 'Loading campaign details...')}
      >
        <div className="h-24 rounded-2xl bg-slate-200/70 dark:bg-zinc-800" />
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
          {[1, 2, 3, 4].map((item) => (
            <div key={item} className="h-24 rounded-2xl bg-slate-200/70 dark:bg-zinc-800" />
          ))}
        </div>
        <div className="h-56 rounded-2xl bg-slate-200/70 dark:bg-zinc-800" />
        <div className="h-64 rounded-2xl bg-slate-200/70 dark:bg-zinc-800" />
      </div>
    );
  }

  const government = campaign.owner_type === 'government' || campaign.type === 'government_psa';
  const hasGeofence = campaign.delivery_mode === 'geofence';
  const clientLocation = [campaign.client_city, campaign.client_state].filter(Boolean).join(', ') || '—';

  return (
    <div className="w-full space-y-5 pb-12 animate-in fade-in duration-200">
      {/* Header & Breadcrumb */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 border-b border-slate-200 dark:border-zinc-800 pb-4">
        <div className="min-w-0">
          <Breadcrumb
            items={[
              {
                label: isAdminPortal ? t('ag.admin.admin_operations', 'Admin Operations') : t('common.super_admin', 'Super Admin'),
                path: portalHomePath,
                icon: FleetIcons.Dashboard,
              },
              {
                label: isAdminPortal ? t('admin.campaign_mapping.title', 'Campaign Mapping') : t('superadmin.campaigns.title', 'Global Campaign Control'),
                path: campaignListPath,
              },
              { label: campaign.code || `#${id}` },
            ]}
            className="mb-2"
          />
          <div className="flex items-center gap-2.5 flex-wrap">
            <h1 className="text-xl sm:text-2xl font-black text-slate-900 dark:text-white tracking-tight">
              {campaign.title}
            </h1>
            <span className={`px-2.5 py-0.5 text-[11px] font-black uppercase rounded-full border shadow-2xs ${getStatusBadge(campaign.status)}`}>
              {getStatusLabel(t, campaign.status)}
            </span>
            <span className="px-2.5 py-0.5 text-[11px] font-bold rounded-full bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-300 border border-slate-200 dark:border-zinc-700">
              {campaign.campaign_type || (government ? t('campaigns.types.government_psa', 'Government PSA') : t('campaigns.types.commercial_ad', 'Commercial Ad'))}
            </span>
          </div>
          <p className="text-xs sm:text-sm text-slate-500 dark:text-zinc-400 mt-1 flex items-center gap-2 flex-wrap font-medium">
            <span className="font-mono font-bold text-slate-700 dark:text-zinc-300">{campaign.code}</span>
            <span>·</span>
            <span>{government ? t('superadmin.campaign_details.govt_campaign', 'Government Campaign') : t('superadmin.campaign_details.advertiser_campaign', 'Advertiser Campaign')}</span>
            {campaign.brand_name && (
              <>
                <span>·</span>
                <span className="text-blue-600 dark:text-blue-400 font-bold">{campaign.brand_name}</span>
              </>
            )}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5 w-full lg:w-auto shrink-0">
          {!isAdminPortal && (
            <Link
              to={`/superadmin/ratings?campaignId=${encodeURIComponent(id)}`}
              className="flex-1 sm:flex-none inline-flex items-center justify-center gap-1.5 px-3.5 py-2.5 rounded-xl border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 hover:bg-slate-50 dark:hover:bg-zinc-800 text-xs font-bold text-slate-700 dark:text-zinc-200 transition-colors whitespace-nowrap shadow-2xs"
            >
              <FleetIcons.Star className="w-4 h-4 text-amber-400" />
              <span>{t('qr.view_campaign_ratings', 'View customer ratings')}</span>
            </Link>
          )}
          <RefreshButton onClick={handleRefresh} loading={refreshing} />
          <Link
            to={campaignListPath}
            className="flex-1 sm:flex-none inline-flex items-center justify-center gap-1.5 px-3.5 py-2.5 rounded-xl border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 hover:bg-slate-50 dark:hover:bg-zinc-800 text-xs font-bold text-slate-700 dark:text-zinc-200 transition-colors whitespace-nowrap shadow-2xs"
          >
            <FleetIcons.ArrowLeft className="w-3.5 h-3.5" />
            <span>{isAdminPortal ? t('admin.campaign_mapping.back_to_mapping', 'Back to campaign mapping') : t('superadmin.campaign_details.back_to_campaigns', 'Back to campaigns')}</span>
          </Link>
        </div>
      </div>

      {/* Top Key Metrics Overview */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 shadow-2xs">
          <div className="flex items-center justify-between gap-2">
            <span className="text-[11px] uppercase font-bold tracking-wider text-slate-500 dark:text-zinc-400">
              {t('common.status', 'Campaign Status')}
            </span>
            <span className={`w-2.5 h-2.5 rounded-full ${campaign.status === 'live' ? 'bg-emerald-500 animate-pulse' : campaign.status === 'completed' ? 'bg-slate-400' : 'bg-amber-500'}`} />
          </div>
          <p className="text-lg sm:text-xl font-black text-slate-900 dark:text-white mt-1.5 uppercase">
            {getStatusLabel(t, campaign.status)}
          </p>
          <p className="text-[11px] text-slate-500 dark:text-zinc-400 mt-1 capitalize font-medium">
            {t('common.schedule', 'Schedule')}: {getScheduleStatusLabel(t, campaign.schedule_status || 'scheduled')}
          </p>
        </div>

        <div className="p-4 rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 shadow-2xs">
          <div className="flex items-center justify-between gap-2">
            <span className="text-[11px] uppercase font-bold tracking-wider text-slate-500 dark:text-zinc-400">
              {t('superadmin.campaign_details.payment_sanction', 'Payment / Sanction')}
            </span>
            <IconCreditCard className="w-4 h-4 text-emerald-500 dark:text-emerald-400" />
          </div>
          <p className="text-lg sm:text-xl font-black text-emerald-600 dark:text-emerald-400 mt-1.5 uppercase">
            {getPaymentStatusLabel(t, campaign.payment_status)}
          </p>
          <p className="text-[11px] text-slate-500 dark:text-zinc-400 mt-1 font-medium">
            ₹{Number(campaign.budget || 0).toLocaleString('en-IN')} {t('campaigns.total_budget', 'total budget')}
          </p>
        </div>

        <div className="p-4 rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 shadow-2xs">
          <div className="flex items-center justify-between gap-2">
            <span className="text-[11px] uppercase font-bold tracking-wider text-slate-500 dark:text-zinc-400">
              {t('common.duration', 'Flight Duration')}
            </span>
            <IconCalendar className="w-4 h-4 text-blue-500 dark:text-blue-400" />
          </div>
          <p className="text-lg sm:text-xl font-black text-slate-900 dark:text-white mt-1.5">
            {scheduleMetrics?.durationDays} {scheduleMetrics?.durationDays === 1 ? t('common.day', 'Day') : t('common.days', 'Days')}
          </p>
          <p className="text-[11px] text-slate-500 dark:text-zinc-400 mt-1 font-medium">
            {scheduleMetrics?.startFormatted}
          </p>
        </div>

        <div className="p-4 rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 shadow-2xs">
          <div className="flex items-center justify-between gap-2">
            <span className="text-[11px] uppercase font-bold tracking-wider text-slate-500 dark:text-zinc-400">
              {t('superadmin.campaign_details.last_dispatch', 'Edge Dispatch')}
            </span>
            <FleetIcons.Signal className="w-4 h-4 text-indigo-500 dark:text-indigo-400" />
          </div>
          <p className="text-lg sm:text-xl font-black text-slate-900 dark:text-white mt-1.5">
            {campaign.last_dispatch_count || 0} {t('superadmin.campaign_details.devices_count', 'device(s)')}
          </p>
          <p className="text-[11px] text-slate-500 dark:text-zinc-400 mt-1 font-medium capitalize">
            {getScheduleStatusLabel(t, campaign.dispatch_status || 'normal')}
          </p>
        </div>
      </div>

      {/* Location & Geofencing Section (when delivery mode is geofence) */}
      {hasGeofence && (
        <section className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 shadow-2xs space-y-3">
          <div className="flex items-center gap-2 border-b border-slate-100 dark:border-zinc-800 pb-3">
            <FleetIcons.Pin className="w-4 h-4 text-blue-600 dark:text-blue-400" />
            <h2 className="text-sm font-black text-slate-900 dark:text-white uppercase tracking-wider">
              {t('geofence.title', 'Location & Geofencing')}
            </h2>
          </div>
          <CampaignGeofenceSummary campaign={campaign} />
        </section>
      )}

      {/* Campaign Flight Schedule, Dates & Timing Window */}
      <section className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 sm:p-6 shadow-2xs space-y-5">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 border-b border-slate-100 dark:border-zinc-800 pb-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-blue-50 dark:bg-blue-950/50 border border-blue-200 dark:border-blue-900/60 text-blue-600 dark:text-blue-400 flex items-center justify-center shrink-0">
              <IconCalendar className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-base sm:text-lg font-black text-slate-900 dark:text-white tracking-tight">
                {t('campaign_details.broadcast_schedule', 'Campaign Flight Schedule & Broadcast Window')}
              </h2>
              <p className="text-xs text-slate-500 dark:text-zinc-400 mt-0.5">
                {t('campaign_details.schedule_subtitle', 'Exact duration timing, daily broadcast hours, active calendar dates and transit airtime')}
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2 flex-wrap">
            <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-slate-100 dark:bg-zinc-800 text-slate-700 dark:text-zinc-200 border border-slate-200 dark:border-zinc-700">
              <IconClock className="w-3.5 h-3.5 text-blue-500 dark:text-blue-400" />
              <span>{scheduleMetrics?.durationDays} {scheduleMetrics?.durationDays === 1 ? t('campaigns.day_total', 'Day Total') : t('campaigns.days_flight', 'Days Flight')}</span>
            </span>
            <span className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-black uppercase border ${getStatusBadge(campaign.status)}`}>
              {campaign.status === 'completed' ? (
                <>
                  <FleetIcons.Check className="w-3.5 h-3.5" />
                  <span>{t('campaigns.flight_ended', 'Flight Ended (Completed)')}</span>
                </>
              ) : campaign.status === 'live' ? (
                <>
                  <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
                  <span>{t('campaigns.broadcasting_live', 'Broadcasting Live')}</span>
                </>
              ) : (
                <>
                  <IconClock className="w-3.5 h-3.5" />
                  <span>{t('campaigns.waiting_window', 'Waiting for Window')}</span>
                </>
              )}
            </span>
          </div>
        </div>

        {/* 4 Highlight Stat Cards for Timing */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
          <div className="p-4 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200/80 dark:border-zinc-800 space-y-1">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-bold uppercase tracking-wider text-indigo-600 dark:text-indigo-400">{t('campaigns.flight_dates', 'Flight Dates')}</span>
              <IconCalendar className="w-4 h-4 text-indigo-500" />
            </div>
            <p className="text-sm font-black text-slate-900 dark:text-white mt-1">
              {scheduleMetrics?.startFormatted}
            </p>
            <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium">
              {t('common.to', 'to')} <strong className="text-slate-800 dark:text-zinc-200">{scheduleMetrics?.endFormatted}</strong>
            </p>
            <div className="pt-1 text-[11px] font-bold text-indigo-700 dark:text-indigo-300">
              {t('common.total', 'Total')}: {scheduleMetrics?.durationDays} {scheduleMetrics?.durationDays === 1 ? t('common.day', 'Day') : t('common.days', 'Days')}
            </div>
          </div>

          <div className="p-4 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200/80 dark:border-zinc-800 space-y-1">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-bold uppercase tracking-wider text-blue-600 dark:text-blue-400">{t('campaigns.daily_window', 'Daily Window')}</span>
              <IconClock className="w-4 h-4 text-blue-500" />
            </div>
            <p className="text-sm font-black text-slate-900 dark:text-white mt-1">
              {scheduleMetrics?.startTimeDisplay} – {scheduleMetrics?.endTimeDisplay}
            </p>
            <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium">
              {t('common.timezone', 'Timezone')}: <strong className="text-slate-800 dark:text-zinc-200">{t('common.ist_tz', 'IST (+05:30)')}</strong>
            </p>
            <div className="pt-1 text-[11px] font-bold text-blue-700 dark:text-blue-300">
              {t('campaigns.airtime_approx', 'Airtime: ~')}{scheduleMetrics?.diffMinutes} {t('campaigns.mins_day', 'mins / day')} ({scheduleMetrics?.diffHours} {t('common.hrs', 'hrs')})
            </div>
          </div>

          <div className="p-4 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200/80 dark:border-zinc-800 space-y-1">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-bold uppercase tracking-wider text-emerald-600 dark:text-emerald-400">{t('campaigns.slot_playtime', 'Slot Playtime')}</span>
              <IconPlay className="w-4 h-4 text-emerald-500" />
            </div>
            <p className="text-sm font-black text-slate-900 dark:text-white mt-1">
              {campaign.duration_per_play_sec || 15} {t('campaigns.s_per_play', 's Per Play')}
            </p>
            <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium">
              {t('campaigns.slot_type', 'Slot type')}: <strong className="text-slate-800 dark:text-zinc-200 capitalize">{campaign.slot_type || 'exclusive'}</strong>
            </p>
            <div className="pt-1 text-[11px] font-bold text-emerald-700 dark:text-emerald-300">
              {t('campaigns.frequency', 'Frequency')}: {campaign.frequency || 'Daily loop'}
            </div>
          </div>

          <div className="p-4 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200/80 dark:border-zinc-800 space-y-1">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-bold uppercase tracking-wider text-purple-600 dark:text-purple-400">{t('campaigns.active_days', 'Active Days')}</span>
              <FleetIcons.Check className="w-4 h-4 text-purple-500" />
            </div>
            <p className="text-sm font-black text-slate-900 dark:text-white mt-1 truncate" title={scheduleMetrics?.activeDaysFormatted}>
              {scheduleMetrics?.activeDaysFormatted}
            </p>
            <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium">
              {t('campaigns.auto_schedule', 'Auto Schedule')}: <strong className={campaign.auto_schedule_enabled ? 'text-emerald-600 dark:text-emerald-400' : 'text-slate-500'}>{campaign.auto_schedule_enabled ? t('common.enabled', 'Enabled') : t('common.manual', 'Manual')}</strong>
            </p>
            <div className="pt-1 text-[11px] font-bold text-purple-700 dark:text-purple-300">
              {t('campaigns.manual_pause', 'Manual Pause')}: {campaign.manual_pause ? t('common.yes_paused', 'Yes (Paused)') : t('common.no', 'No')}
            </div>
          </div>
        </div>

        {/* 24-Hour Visual Airtime Bar */}
        <div className="p-4 bg-slate-50 dark:bg-zinc-800/60 border border-slate-200/80 dark:border-zinc-800 rounded-xl space-y-2">
          <div className="flex flex-wrap items-center justify-between gap-2 text-[11px] font-bold text-slate-600 dark:text-zinc-300">
            <span>{t('campaigns.midnight_start', '00:00 (Midnight)')}</span>
            <span className="inline-flex items-center gap-1.5 text-blue-700 dark:text-blue-400 font-black">
              <IconClock className="w-3.5 h-3.5" />
              <span>{t('campaigns.active_flight', 'Active Broadcast Flight:')} {scheduleMetrics?.startTimeDisplay} {t('common.to', 'to')} {scheduleMetrics?.endTimeDisplay} ({scheduleMetrics?.diffMinutes} {t('campaigns.mins_daily', 'mins daily')})</span>
            </span>
            <span>{t('campaigns.midnight_end', '24:00 (Midnight)')}</span>
          </div>
          <div className="w-full h-3 bg-slate-200/70 dark:bg-zinc-700/80 rounded-full overflow-hidden flex relative border border-slate-200 dark:border-zinc-700">
            <div
              className="h-full bg-gradient-to-r from-blue-600 to-indigo-600 rounded-full"
              style={{
                marginLeft: `${Math.max(0, ((scheduleMetrics?.startMinutes || 0) / 1440) * 100)}%`,
                width: `${Math.max(2, Math.min(100, ((scheduleMetrics?.diffMinutes || 15) / 1440) * 100))}%`,
              }}
            />
          </div>
          <p className="text-[11px] text-slate-500 dark:text-zinc-400 text-center font-medium">
            {t('campaigns.airtime_bar_help', 'Displays on connected edge devices only during the highlighted time window. Once this flight duration finishes, status automatically transitions to Completed.')}
          </p>
        </div>
      </section>

      {/* Client & Advertiser Overview */}
      {(campaign.client_name || campaign.client_company || campaign.client_phone || campaign.client_email || campaign.client_city) && (
        <section className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 sm:p-6 shadow-2xs space-y-4">
          <div className="flex items-center gap-2 border-b border-slate-100 dark:border-zinc-800 pb-3">
            <IconMegaphone className="w-4 h-4 text-blue-600 dark:text-blue-400" />
            <h2 className="text-sm font-black text-slate-900 dark:text-white uppercase tracking-wider">
              {t('campaign_details.client_profile', 'Client & Advertiser Profile')}
            </h2>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 text-xs">
            <div className="p-3.5 bg-slate-50 dark:bg-zinc-800/60 rounded-xl border border-slate-200/80 dark:border-zinc-800 space-y-1">
              <span className="inline-flex items-center gap-1.5 text-slate-500 dark:text-zinc-400 font-semibold">
                <FleetIcons.Profile className="w-3.5 h-3.5" />
                <span>{t('campaign_details.client_contact', 'Client / Contact')}</span>
              </span>
              <p className="font-bold text-slate-900 dark:text-white">{campaign.client_name || '—'}</p>
              <p className="text-[11px] text-blue-600 dark:text-blue-400 font-bold">{campaign.client_company || '—'}</p>
            </div>

            <div className="p-3.5 bg-slate-50 dark:bg-zinc-800/60 rounded-xl border border-slate-200/80 dark:border-zinc-800 space-y-1">
              <span className="inline-flex items-center gap-1.5 text-slate-500 dark:text-zinc-400 font-semibold">
                <IconPhone className="w-3.5 h-3.5" />
                <span>{t('campaign_details.contact_details', 'Contact Details')}</span>
              </span>
              <p className="font-bold text-slate-900 dark:text-white">{campaign.client_phone || '—'}</p>
              <p className="text-[11px] text-slate-500 dark:text-zinc-400 truncate">{campaign.client_email || '—'}</p>
            </div>

            <div className="p-3.5 bg-slate-50 dark:bg-zinc-800/60 rounded-xl border border-slate-200/80 dark:border-zinc-800 space-y-1">
              <span className="inline-flex items-center gap-1.5 text-slate-500 dark:text-zinc-400 font-semibold">
                <FleetIcons.Pin className="w-3.5 h-3.5" />
                <span>{t('common.location', 'Location')}</span>
              </span>
              <p className="font-bold text-slate-900 dark:text-white">{clientLocation}</p>
              <p className="text-[11px] text-slate-500 dark:text-zinc-400 truncate">{campaign.client_address || '—'}</p>
            </div>

            <div className="p-3.5 bg-slate-50 dark:bg-zinc-800/60 rounded-xl border border-slate-200/80 dark:border-zinc-800 space-y-1">
              <span className="inline-flex items-center gap-1.5 text-slate-500 dark:text-zinc-400 font-semibold">
                <IconScreen className="w-3.5 h-3.5" />
                <span>{t('campaign_details.targeting_placement', 'Targeting & Placement')}</span>
              </span>
              <p className="font-bold text-slate-900 dark:text-white">{campaign.targeting_mode || (hasGeofence ? t('geofence.title', 'Location & Geofencing') : 'All Screens')}</p>
              <p className="text-[11px] text-slate-500 dark:text-zinc-400">{campaign.placement || 'Rear Screen'}</p>
            </div>
          </div>
        </section>
      )}

      {/* MEDIA CREATIVES SECTION */}
      <section className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 sm:p-6 shadow-2xs space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-100 dark:border-zinc-800 pb-3">
          <div className="flex items-center gap-2">
            <IconVideo className="w-4 h-4 text-blue-600 dark:text-blue-400" />
            <h2 className="text-sm font-black text-slate-900 dark:text-white uppercase tracking-wider">
              {t('superadmin.campaign_details.media_creatives', 'Campaign Media Creatives')}
            </h2>
          </div>
          <span className="text-xs font-bold px-3 py-1 rounded-full bg-blue-50 dark:bg-blue-950/60 text-blue-700 dark:text-blue-300 border border-blue-200 dark:border-blue-800">
            {(campaign.media || []).length} {t('campaign_details.attached_assets', 'Creative Asset(s)')}
          </span>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {(campaign.media || []).map((media, idx) => {
            const rawUrl = media.file_url || media.fileUrl || '';
            const resolved = resolveFileUrl(rawUrl);
            const rawType = String(media.media_type || media.mediaType || '').toLowerCase();
            const isVideo = rawType === 'video' || /\.(mp4|mov|webm)$/i.test(rawUrl);
            const isPdf = rawType === 'pdf' || /\.pdf$/i.test(rawUrl);
            const isUrl = rawType === 'url' || /youtube\.com|youtu\.be/i.test(rawUrl);
            const ytId = isUrl ? extractYouTubeId(rawUrl) : null;
            const durationSec = media.display_duration_sec || media.duration_sec || campaign.duration_per_play_sec || 15;
            const filename = rawUrl.split('/').pop() || `${t('common.creative', 'Creative')} #${idx + 1}`;
            const mediaFailKey = `${id}:${media.id || idx}`;
            const imageFailed = Boolean(failedMediaKeys[mediaFailKey]);

            return (
              <div
                key={media.id || idx}
                className="flex flex-col justify-between rounded-2xl overflow-hidden border border-slate-200 dark:border-zinc-800 bg-slate-50 dark:bg-zinc-800/50 shadow-2xs transition-all hover:shadow-md"
              >
                <div className="p-3 bg-white dark:bg-zinc-900 border-b border-slate-100 dark:border-zinc-800 flex items-center justify-between text-xs">
                  <div className="flex items-center gap-2">
                    <span className="w-5 h-5 rounded-full bg-slate-900 dark:bg-zinc-950 text-white flex items-center justify-center text-[10px] font-black">
                      #{idx + 1}
                    </span>
                    <span className="px-2 py-0.5 rounded-md text-[10px] font-black uppercase tracking-wider bg-blue-50 dark:bg-blue-950/60 text-blue-700 dark:text-blue-300 border border-blue-200 dark:border-blue-800">
                      {isVideo ? t('media.types.video', 'Video') : isPdf ? t('media.types.pdf_vector', 'PDF Vector') : ytId ? t('media.types.youtube', 'YouTube') : isUrl ? t('media.types.cloud_stream', 'Cloud Stream') : t('media.types.image', 'Image')}
                    </span>
                  </div>
                  <span className="inline-flex items-center gap-1 text-[11px] font-bold text-slate-600 dark:text-zinc-300 bg-slate-100 dark:bg-zinc-800 px-2 py-0.5 rounded-md">
                    <IconClock className="w-3 h-3 text-slate-500 dark:text-zinc-400" />
                    <span>{durationSec} {t('media.s_airtime', 's airtime')}</span>
                  </span>
                </div>

                <div className="p-3 flex-1 flex flex-col justify-center">
                  {isVideo && (
                    <div className="rounded-xl overflow-hidden bg-black border border-slate-200 dark:border-zinc-800">
                      <video
                        controls
                        preload="metadata"
                        playsInline
                        src={resolved}
                        className="w-full aspect-video object-contain bg-black"
                      />
                    </div>
                  )}

                  {!isVideo && !isPdf && !isUrl && (
                    imageFailed ? (
                      <div className="rounded-xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 aspect-video flex flex-col items-center justify-center p-4 text-center gap-1.5">
                        <IconImage className="w-8 h-8 text-slate-400 dark:text-zinc-500" />
                        <p className="text-xs font-bold text-slate-600 dark:text-zinc-300 truncate max-w-full">{filename}</p>
                        <p className="text-[11px] text-slate-400 dark:text-zinc-500">
                          {t('media.preview_unavailable', 'Preview unavailable')}
                        </p>
                      </div>
                    ) : (
                      <div className="rounded-xl overflow-hidden bg-slate-900 border border-slate-200 dark:border-zinc-800 flex items-center justify-center">
                        <img
                          src={resolved}
                          alt={`${t('common.creative', 'Creative')} #${idx + 1}`}
                          className="w-full aspect-video object-contain"
                          loading="lazy"
                          onError={() => {
                            setFailedMediaKeys((prev) => ({ ...prev, [mediaFailKey]: true }));
                          }}
                        />
                      </div>
                    )
                  )}

                  {isPdf && (
                    <div className="p-4 bg-white dark:bg-zinc-900 rounded-xl border border-slate-200 dark:border-zinc-800 text-center space-y-3">
                      <div className="w-12 h-12 rounded-2xl bg-rose-50 dark:bg-rose-950/50 border border-rose-200 dark:border-rose-900/60 flex items-center justify-center text-rose-600 dark:text-rose-400 mx-auto">
                        <IconDocument className="w-6 h-6" />
                      </div>
                      <div>
                        <p className="text-xs font-bold text-slate-800 dark:text-white break-all">{filename}</p>
                        <p className="text-[11px] text-slate-500 dark:text-zinc-400 mt-0.5">
                          {media.file_size || 'Vector'} {t('media.vector_transit_doc', '· Vector Document for Transit Displays')}
                        </p>
                      </div>
                      <a
                        href={resolved}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-slate-900 hover:bg-slate-800 dark:bg-zinc-800 dark:hover:bg-zinc-700 text-white text-xs font-bold shadow-xs transition-colors"
                      >
                        <span>{t('media.open_pdf', 'Open PDF in New Tab')}</span>
                        <FleetIcons.ExternalLink className="w-3.5 h-3.5" />
                      </a>
                    </div>
                  )}

                  {isUrl && ytId && (
                    <div className="rounded-xl overflow-hidden bg-black border border-slate-200 dark:border-zinc-800">
                      <iframe
                        src={`https://www.youtube-nocookie.com/embed/${ytId}`}
                        title={t('media.types.youtube', 'YouTube Creative Player')}
                        className="w-full aspect-video border-0"
                        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                        allowFullScreen
                      />
                    </div>
                  )}

                  {isUrl && !ytId && (
                    <div className="p-4 bg-white dark:bg-zinc-900 rounded-xl border border-slate-200 dark:border-zinc-800 space-y-2 text-center">
                      <IconLink className="w-8 h-8 text-blue-500 mx-auto" />
                      <p className="text-xs font-bold text-slate-900 dark:text-white break-all">{filename}</p>
                      <p className="text-[11px] text-blue-600 dark:text-blue-400 font-mono break-all">{rawUrl}</p>
                      <a
                        href={rawUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl border border-slate-200 dark:border-zinc-700 hover:bg-slate-50 dark:hover:bg-zinc-800 text-xs font-bold text-slate-700 dark:text-zinc-200 text-center"
                      >
                        <span>{t('media.visit_stream_link', 'Visit Stream Link')}</span>
                        <FleetIcons.ExternalLink className="w-3.5 h-3.5" />
                      </a>
                    </div>
                  )}
                </div>

                <div className="p-3 bg-white dark:bg-zinc-900 border-t border-slate-100 dark:border-zinc-800 flex items-center justify-between text-[11px] text-slate-500 dark:text-zinc-400">
                  <span>{media.resolution || '1080p Stream'}</span>
                  <span>{media.file_size || 'Available'}</span>
                  {resolved && (
                    <a
                      href={resolved}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="font-bold text-blue-600 dark:text-blue-400 hover:underline flex items-center gap-1"
                    >
                      <span>{t('media.view', 'View')}</span>
                      <FleetIcons.ExternalLink className="w-3 h-3" />
                    </a>
                  )}
                </div>
              </div>
            );
          })}

          {!(campaign.media || []).length && (
            <div className="col-span-full p-8 text-center bg-slate-50 dark:bg-zinc-800/40 rounded-2xl border border-slate-200 dark:border-zinc-800">
              <IconVideo className="w-10 h-10 text-slate-300 dark:text-zinc-600 mx-auto mb-2" />
              <p className="text-xs font-bold text-slate-600 dark:text-zinc-400">
                {t('superadmin.campaign_details.no_media', 'No media attached.')}
              </p>
            </div>
          )}
        </div>
      </section>

      {isAdminPortal && (
        <>
          {/* Routes, Screens & Fleet Hardware Section */}
          <section className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 shadow-2xs">
            <h2 className="font-black text-slate-900 dark:text-white flex items-center gap-2">
              <IconScreen className="w-4 h-4 text-blue-600 dark:text-blue-400" />
              <span>{t('superadmin.campaign_details.routes_screens_title', 'Routes, buses, screens & edge devices')}</span>
            </h2>
            <div className="space-y-3 mt-4">
              {(campaign.targets || []).map((target) => (
                <details key={target.id} open className="rounded-xl border border-slate-200 dark:border-zinc-700 p-3">
                  <summary className="cursor-pointer font-bold text-sm text-slate-900 dark:text-white">
                    {target.route?.name || `Route #${target.route_id}`} · {target.vehicles_count || 0} {t('common.buses', 'buses')} · {target.screens_count || 0} {t('common.screens', 'screens')}
                  </summary>
                  <div className="mt-3 grid lg:grid-cols-2 gap-3">
                    {(target.vehicles || []).map((vehicle) => {
                      const screens = (target.screens || []).filter(
                        (screen) => Number(screen.vehicle_id) === Number(vehicle.id) || Number(screen.edge_device_id) === Number(vehicle.edge_device_id)
                      );
                      return (
                        <div key={vehicle.id} className="rounded-lg bg-slate-50 dark:bg-zinc-800 p-3">
                          <strong className="text-xs dark:text-white">{vehicle.bus_number}</strong>
                          <p className="text-[11px] text-slate-500 dark:text-zinc-400">
                            {t('common.edge', 'Edge')}: {vehicle.edgeDevice?.box_id || 'Not linked'} · {vehicle.edgeDevice?.status || 'offline'}
                          </p>
                          <div className="flex flex-wrap gap-1 mt-2">
                            {screens.map((screen) => (
                              <span key={screen.id} className="px-2 py-1 text-[10px] font-bold rounded bg-purple-50 dark:bg-purple-950/40 text-purple-700 dark:text-purple-300 border border-purple-200 dark:border-purple-800">
                                {screen.code} · {getStatusLabel(t, screen.status)}
                              </span>
                            ))}
                            {screens.length === 0 && (
                              <span className="text-[10px] text-amber-600 dark:text-amber-400">
                                {t('superadmin.campaign_details.no_individual_screens', 'No individually selected screens')}
                              </span>
                            )}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </details>
              ))}
              {!(campaign.targets || []).length && (
                <p className="text-xs text-slate-500 dark:text-zinc-400">
                  {t('superadmin.campaign_details.no_targeting', 'No targeting records.')}
                </p>
              )}
            </div>
          </section>

          {/* Booked Slots Table */}
          <section className="rounded-2xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 shadow-2xs">
            <h2 className="font-black text-slate-900 dark:text-white">
              {t('superadmin.campaign_details.booked_slots', 'Booked slots')}
            </h2>
            <div className="mt-4 overflow-x-auto">
              <table className="w-full min-w-[640px] text-left text-xs">
                <thead className="text-slate-500 dark:text-zinc-400 uppercase">
                  <tr>
                    <th className="py-2 pr-4">{t('superadmin.campaign_details.th_resource', 'Resource')}</th>
                    <th className="py-2 pr-4">{t('common.dates', 'Dates')}</th>
                    <th className="py-2 pr-4">{t('common.time', 'Time')}</th>
                    <th className="py-2 pr-4">{t('common.days', 'Days')}</th>
                    <th className="py-2">{t('common.status', 'Status')}</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 dark:divide-zinc-800">
                  {(campaign.slots || []).map((slot) => (
                    <tr key={slot.id}>
                      <td className="py-2.5 pr-4 font-bold text-slate-800 dark:text-zinc-200">
                        {slot.screen?.code ? `Screen ${slot.screen.code}` : slot.vehicle?.bus_number ? `Bus ${slot.vehicle.bus_number}` : `Route #${slot.route_id}`}
                      </td>
                      <td className="py-2.5 pr-4 text-slate-500 dark:text-zinc-400">
                        {slot.start_date} {t('common.to', 'to')} {slot.end_date}
                      </td>
                      <td className="py-2.5 pr-4 text-slate-500 dark:text-zinc-400">
                        {String(slot.start_time || '').slice(0, 5)}-{String(slot.end_time || '').slice(0, 5)} {t('common.ist', 'IST')}
                      </td>
                      <td className="py-2.5 pr-4 text-slate-500 dark:text-zinc-400">
                        {formatDays(slot.active_days, t('common.every_day', 'Every day'))}
                      </td>
                      <td className="py-2.5">
                        <span className={`px-2 py-1 rounded-lg font-bold ${slot.status === 'active' ? 'bg-emerald-50 text-emerald-700 dark:bg-emerald-950/40 dark:text-emerald-300' : 'bg-slate-100 text-slate-600 dark:bg-zinc-800 dark:text-zinc-400'}`}>
                          {getStatusLabel(t, slot.status)}
                        </span>
                      </td>
                    </tr>
                  ))}
                  {!(campaign.slots || []).length && (
                    <tr>
                      <td colSpan="5" className="py-6 text-center text-slate-500 dark:text-zinc-400">
                        {t('superadmin.campaign_details.no_slots', 'No slot records.')}
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </section>
        </>
      )}
    </div>
  );
};

export default SuperCampaignDetailsPage;
