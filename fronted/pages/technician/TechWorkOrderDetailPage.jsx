import { useState, useEffect, useCallback } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { useTranslation } from '../../hooks/useTranslation';
import { FleetIcons } from '../../components/FleetIcons';
import { useTechnicianApp } from '../../hooks/technician/useTechnicianApp';
import toast from 'react-hot-toast';
import { Breadcrumb } from '../../components/ui/Breadcrumb';

const STATUS_BADGES = {
  dispatched: {
    label: 'Dispatched',
    color: 'bg-blue-50 dark:bg-blue-950/40 text-blue-700 dark:text-blue-300 border-blue-200 dark:border-blue-800',
    dot: 'bg-blue-500',
  },
  on_site: {
    label: 'On-Site',
    color: 'bg-amber-50 dark:bg-amber-950/40 text-amber-700 dark:text-amber-300 border-amber-200 dark:border-amber-800',
    dot: 'bg-amber-500 animate-pulse',
  },
  resolved: {
    label: 'Resolved',
    color: 'bg-emerald-50 dark:bg-emerald-950/40 text-emerald-700 dark:text-emerald-300 border-emerald-200 dark:border-emerald-800',
    dot: 'bg-emerald-500',
  },
  approved: {
    label: 'Approved',
    color: 'bg-purple-50 dark:bg-purple-950/40 text-purple-700 dark:text-purple-300 border-purple-200 dark:border-purple-800',
    dot: 'bg-purple-500',
  },
  submitted: {
    label: 'Pending Assignment',
    color: 'bg-amber-100 dark:bg-amber-950/50 text-amber-800 dark:text-amber-300 border-amber-300 dark:border-amber-700 font-semibold',
    dot: 'bg-amber-500 animate-ping',
  },
  closed: {
    label: 'Closed',
    color: 'bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-400 border-slate-300 dark:border-zinc-700',
    dot: 'bg-slate-400',
  },
  rejected: {
    label: 'Rejected',
    color: 'bg-red-50 dark:bg-red-950/40 text-red-700 dark:text-red-400 border-red-200 dark:border-red-800',
    dot: 'bg-red-500',
  },
};

const URGENCY_BADGES = {
  critical: 'bg-red-100 dark:bg-red-950/50 text-red-700 dark:text-red-400 border-red-200 dark:border-red-800 font-bold',
  high: 'bg-amber-100 dark:bg-amber-950/50 text-amber-700 dark:text-amber-400 border-amber-200 dark:border-amber-800 font-semibold',
  normal: 'bg-blue-50 dark:bg-blue-950/30 text-blue-700 dark:text-blue-400 border-blue-200 dark:border-blue-800',
  low: 'bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-400 border-zinc-200 dark:border-zinc-700',
};

function formatSlaCountdown(slaDueAt, status, t) {
  const st = (status || '').toLowerCase();
  if (['resolved', 'closed', 'rejected'].includes(st)) {
    return {
      type: 'resolved',
      text: t ? t('technician.sla_resolved', 'Resolved') : 'Resolved',
      color: 'text-emerald-700 dark:text-emerald-400 bg-emerald-50 dark:bg-emerald-950/30 border-emerald-200 dark:border-emerald-800',
    };
  }
  if (!slaDueAt) return null;
  const due = new Date(slaDueAt).getTime();
  if (isNaN(due)) return null;
  const now = Date.now();
  const diff = due - now;
  if (diff <= 0) {
    const overdueMins = Math.abs(Math.round(diff / (60 * 1000)));
    const h = Math.floor(overdueMins / 60);
    const m = overdueMins % 60;
    const timeStr = h > 0 ? `${h}h ${m}m` : `${m}m`;
    return {
      type: 'overdue',
      text: t ? t('technician.sla_overdue', 'Overdue by {{time}}', { time: timeStr }) : `Overdue by ${timeStr}`,
      color: 'text-red-700 dark:text-red-400 bg-red-100 dark:bg-red-950/60 border-red-300 dark:border-red-800 font-bold animate-pulse',
    };
  }
  const remMins = Math.round(diff / (60 * 1000));
  const h = Math.floor(remMins / 60);
  const m = remMins % 60;
  const timeStr = h > 0 ? `${h}h ${m}m` : `${m}m`;
  return {
    type: 'pending',
    text: t ? t('technician.sla_left', '{{time}} left', { time: timeStr }) : `${timeStr} left`,
    color: diff < 3600 * 1000
      ? 'text-amber-700 dark:text-amber-400 bg-amber-100 dark:bg-amber-950/60 border-amber-300 dark:border-amber-800 font-bold'
      : 'text-blue-700 dark:text-blue-400 bg-blue-50 dark:bg-blue-950/40 border-blue-200 dark:border-blue-800',
  };
}

export const TechWorkOrderDetailPage = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { t } = useTranslation();
  const isSuperAdmin = window.location.pathname.startsWith('/superadmin');
  const basePath = isSuperAdmin ? '/superadmin/technician' : '/technician';

  const {
    selectedWorkOrder: order,
    workOrderDetailLoading: loading,
    actionLoading,
    loadWorkOrderDetail,
    clearWorkOrderDetail,
    setWorkOrderStatus,
  } = useTechnicianApp();

  const [isResolveModalOpen, setIsResolveModalOpen] = useState(false);
  const [resolutionNotes, setResolutionNotes] = useState('');

  const fetchDetail = useCallback(() => {
    if (id) {
      loadWorkOrderDetail(id).catch((err) => {
        toast.error(err?.message || 'Work order not found or access denied');
      });
    }
  }, [id, loadWorkOrderDetail]);

  useEffect(() => {
    fetchDetail();
    return () => {
      clearWorkOrderDetail();
    };
  }, [fetchDetail, clearWorkOrderDetail]);

  // Action: Mark Arrived On-Site
  const handleMarkOnSite = async () => {
    if (!order) return;
    try {
      await toast.promise(
        setWorkOrderStatus(order.id, 'on_site'),
        {
          loading: 'Updating arrival status...',
          success: 'Status updated to On-Site!',
          error: (err) => err?.message || 'Failed to update status',
        }
      );
      fetchDetail();
    } catch {
      // toast.promise displays the API error.
    }
  };

  // {t('technician.work_orders.submit_resolution')}
  const handleConfirmResolve = async (e) => {
    e.preventDefault();
    if (!order) return;
    if (!resolutionNotes.trim()) {
      toast.error('Please describe what was repaired or resolved.');
      return;
    }

    try {
      await toast.promise(
        setWorkOrderStatus(order.id, 'resolved', resolutionNotes.trim()),
        {
          loading: 'Submitting resolution notes...',
          success: 'Work order marked resolved successfully!',
          error: (err) => err?.message || 'Failed to resolve work order',
        }
      );
      setIsResolveModalOpen(false);
      fetchDetail();
    } catch {
      // toast.promise displays the API error.
    }
  };

  const copyCode = () => {
    if (order?.code) {
      navigator.clipboard.writeText(order.code);
      toast.success(`Copied ${order.code} to clipboard!`);
    }
  };

  if (loading && !order) {
    return (
      <div className="w-full p-12 text-center space-y-4 animate-in fade-in duration-200">
        <div className="w-10 h-10 mx-auto border-3 border-blue-600 border-t-transparent rounded-full animate-spin"></div>
        <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium">
          {t('ag.technician.techworkorderdetailpage.loading_work_order_details', 'Loading work order details...')}
        </p>
      </div>
    );
  }

  if (!order) {
    return (
      <div className="w-full bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-12 text-center shadow-sm space-y-4">
        <div className="w-12 h-12 rounded-2xl bg-amber-50 dark:bg-amber-950/40 text-amber-600 dark:text-amber-400 flex items-center justify-center mx-auto">
          <FleetIcons.Alert className="w-6 h-6 text-amber-500" />
        </div>
        <h2 className="text-base font-black text-slate-900 dark:text-white">
          {t('ag.technician.techworkorderdetailpage.work_order_not_found', 'Work Order Not Found')}
        </h2>
        <p className="text-xs text-slate-500 dark:text-zinc-400 max-w-sm mx-auto">
          {t('ag.technician.techworkorderdetailpage.the_requested_work_order_could_not_be_loaded', 'The requested work order could not be loaded or you do not have permission to view it.')}
        </p>
        <button
          onClick={() => navigate(`${basePath}/work-orders`)}
          className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white text-xs font-bold rounded-xl shadow-sm transition-colors"
        >
          {t('ag.technician.techworkorderdetailpage.back_to_work_orders', 'Back to Work Orders')}
        </button>
      </div>
    );
  }

  const statusCfg = STATUS_BADGES[order.status] || {
    label: order.status,
    color: 'bg-slate-100 text-slate-700 border-slate-200',
    dot: 'bg-slate-400',
  };
  const urgencyCls = URGENCY_BADGES[order.urgency] || URGENCY_BADGES.normal;
  const slaInfo = formatSlaCountdown(order.sla_due_at, order.status, t);
  const vehicle = order.vehicle || {};
  const fleet = vehicle.fleet || order.fleet || null;
  const depot = order.depot || {};
  const depotOperator = depot.assignedOperator || depot.assigned_operator || null;
  const depotLatitude = Number(depot.latitude);
  const depotLongitude = Number(depot.longitude);
  const hasDepotCoordinates = Number.isFinite(depotLatitude)
    && Number.isFinite(depotLongitude)
    && Math.abs(depotLatitude) <= 90
    && Math.abs(depotLongitude) <= 180;
  const depotAddress = [depot.address, depot.city, depot.state, depot.pincode, depot.country]
    .filter(Boolean)
    .join(', ');
  const mapQuery = hasDepotCoordinates
    ? `${depotLatitude},${depotLongitude}`
    : (depotAddress || order.depot_name || depot.name || 'Depot');
  const mapHref = `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(mapQuery)}`;
  const mapEmbedHref = `https://www.google.com/maps?q=${encodeURIComponent(mapQuery)}&z=16&output=embed`;
  const busRegistration = order.bus_number || vehicle.bus_number || t('common.unassigned', 'Unassigned');
  const companyName = order.organization?.name || t('common.not_available', 'Not available');
  const fleetName = fleet?.name || t('common.not_available', 'Not available');
  const depotName = order.depot_name || depot.name || t('common.main_transit_yard', 'Main Transit Yard');

  // Robust Arrived On-Site timestamp detection
  const onSiteTime = order.on_site_at || (['on_site', 'resolved', 'closed'].includes(order.status) ? (order.updated_at || order.updatedAt) : null);

  // Stepper steps (Streamlined for Field Execution)
  const steps = [
    {
      key: 'dispatched',
      label: `1. ${t('technician.dispatched', 'Dispatched')}`,
      done: true,
      time: order.dispatched_at,
    },
    {
      key: 'on_site',
      label: `2. ${t('technician.arrived_on_site', 'Arrived On-Site')}`,
      done: ['on_site', 'resolved', 'closed'].includes(order.status),
      active: order.status === 'on_site',
      time: onSiteTime,
    },
    {
      key: 'resolved',
      label: `3. ${t('technician.resolved_tested', 'Resolved & Tested')}`,
      done: ['resolved', 'closed'].includes(order.status),
      active: order.status === 'resolved',
      time: order.resolved_at,
    },
  ];

  return (
    <div className="w-full max-w-full space-y-6 animate-in fade-in duration-200">
      {/* Top Header & Breadcrumb */}
      <div className="relative overflow-hidden space-y-4 rounded-3xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 p-5 sm:p-6 shadow-sm">
        <div className="absolute inset-x-0 top-0 h-1 bg-gradient-to-r from-blue-600 via-indigo-500 to-cyan-500" />
        <Breadcrumb
          items={[
            { label: isSuperAdmin ? t('roles.superadmin', 'Super Admin') : t('roles.technician', 'Technician'), path: isSuperAdmin ? '/superadmin/dashboard' : '/technician/dashboard' },
            ...(isSuperAdmin ? [{ label: t('roles.technician', 'Technician'), path: '/superadmin/technician/work-orders' }] : []),
            { label: t('technician.work_orders', 'Assigned Work Orders'), path: `${basePath}/work-orders` },
            { label: order.code },
          ]}
          className="mb-1"
        />

        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <h1 className="text-xl sm:text-2xl font-black text-slate-900 dark:text-white tracking-tight truncate">
                  {order.code}
                </h1>
                <button
                  onClick={copyCode}
                  title={t('technician.work_orders.copy_code')}
                  className="text-slate-400 hover:text-slate-600 dark:hover:text-zinc-200 text-xs p-1 rounded-md hover:bg-slate-100 dark:hover:bg-zinc-800 transition-colors"
                >
                  <FleetIcons.Copy className="w-3.5 h-3.5 text-slate-400 dark:text-zinc-400" />
                </button>
                <span
                  className={`inline-flex items-center gap-1.5 text-xs font-bold px-2.5 py-0.5 rounded-full border ${statusCfg.color}`}
                >
                  <span className={`w-2 h-2 rounded-full ${statusCfg.dot}`}></span>
                  <span>{t('technician.status.' + order.status, statusCfg.label)}</span>
                </span>
                <span
                  className={`text-[10px] font-bold uppercase tracking-wide px-2.5 py-0.5 rounded-md border ${urgencyCls}`}
                >
                  {t('common.' + (order.urgency || 'normal').toLowerCase(), order.urgency || 'normal')}
                </span>
              </div>
              <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium mt-0.5 break-words">
                {t('ag.technician.techworkorderdetailpage.assigned_on', 'Assigned on')} {order.dispatched_at ? new Date(order.dispatched_at).toLocaleString() : new Date(order.createdAt).toLocaleString()}
                {order.assignedByUser?.name && ` ${t('ag.technician.techworkorderdetailpage.by', 'by')} ${order.assignedByUser.name}`}
              </p>
            </div>
          </div>

          {/* SLA Pill / Badge */}
          {slaInfo && (
            <div className={`px-3.5 py-2 rounded-xl border text-xs font-bold flex items-center gap-1.5 shrink-0 ${slaInfo.color}`}>
              {slaInfo.type === 'overdue' ? (
                <FleetIcons.Alert className="w-3.5 h-3.5 text-red-600 dark:text-red-400 shrink-0" />
              ) : slaInfo.type === 'resolved' ? (
                <FleetIcons.Check className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400 shrink-0" />
              ) : (
                <FleetIcons.Clock className="w-3.5 h-3.5 text-blue-600 dark:text-blue-400 shrink-0" />
              )}
              <span>{slaInfo.text}</span>
            </div>
          )}
        </div>

        <div className="grid grid-cols-2 lg:grid-cols-4 gap-2.5 pt-1">
          <div className="rounded-2xl border border-blue-100 dark:border-blue-900/60 bg-blue-50/70 dark:bg-blue-950/20 p-3 min-w-0">
            <div className="text-[10px] font-black uppercase tracking-wider text-blue-500 dark:text-blue-400">Target Bus</div>
            <div className="mt-1 text-sm font-black font-mono text-slate-900 dark:text-white truncate">{busRegistration}</div>
          </div>
          <div className="rounded-2xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800/60 p-3 min-w-0">
            <div className="text-[10px] font-black uppercase tracking-wider text-slate-400 dark:text-zinc-500">Company</div>
            <div className="mt-1 text-sm font-bold text-slate-900 dark:text-white truncate">{companyName}</div>
          </div>
          <div className="rounded-2xl border border-slate-200 dark:border-zinc-700 bg-slate-50 dark:bg-zinc-800/60 p-3 min-w-0">
            <div className="text-[10px] font-black uppercase tracking-wider text-slate-400 dark:text-zinc-500">Operating Fleet</div>
            <div className="mt-1 text-sm font-bold text-slate-900 dark:text-white truncate">{fleetName}</div>
          </div>
          <a
            href={mapHref}
            target="_blank"
            rel="noopener noreferrer"
            className="group rounded-2xl border border-emerald-200 dark:border-emerald-900/60 bg-emerald-50/70 dark:bg-emerald-950/20 p-3 min-w-0 hover:bg-emerald-100 dark:hover:bg-emerald-950/40 transition-colors"
          >
            <div className="text-[10px] font-black uppercase tracking-wider text-emerald-600 dark:text-emerald-400 flex items-center gap-1">
              <FleetIcons.Pin className="w-3 h-3" /> Field Site
            </div>
            <div className="mt-1 text-sm font-bold text-slate-900 dark:text-white truncate group-hover:text-emerald-700 dark:group-hover:text-emerald-300">{depotName}</div>
          </a>
        </div>
      </div>

      {/* Lifecycle Action Card & Stepper */}
      <div className="bg-white dark:bg-zinc-900 border border-blue-200 dark:border-blue-900/60 rounded-3xl p-5 sm:p-6 shadow-sm space-y-6 overflow-hidden">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-100 dark:border-zinc-800 pb-4">
          <div>
            <h2 className="text-sm font-black text-slate-900 dark:text-white uppercase tracking-wider">
              {t('ag.technician.techworkorderdetailpage.field_execution_lifecycle', 'Field Execution Lifecycle')}
            </h2>
            <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium mt-0.5">
              {t('ag.technician.techworkorderdetailpage.current_progress_and_mandatory_stage_updates', 'Current progress and mandatory stage updates for this ticket')}
            </p>
          </div>

          {/* Action Buttons */}
          <div className="flex items-center gap-2 w-full sm:w-auto shrink-0">
            {order.status === 'dispatched' && (
              <button
                onClick={handleMarkOnSite}
                disabled={actionLoading}
                className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-5 py-3 bg-amber-500 hover:bg-amber-600 text-white text-xs font-black rounded-xl shadow-md shadow-amber-500/20 transition-all active:scale-95 disabled:opacity-50"
              >
                <FleetIcons.Pin className="w-3.5 h-3.5 text-white" />
                <span>{t('technician.work_orders.mark_arrived')}</span>
              </button>
            )}

            {order.status === 'on_site' && (
              <button
                onClick={() => setIsResolveModalOpen(true)}
                disabled={actionLoading}
                className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-5 py-3 bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-black rounded-xl shadow-md shadow-emerald-600/20 transition-all active:scale-95 disabled:opacity-50"
              >
                <FleetIcons.Check className="w-3.5 h-3.5 text-white" />
                <span>{t('technician.work_orders.resolve_job')}</span>
              </button>
            )}

            {['resolved', 'closed'].includes(order.status) && (
              <div className="flex items-center gap-2">
                <div className="inline-flex items-center gap-1.5 px-4 py-2 bg-emerald-50 dark:bg-emerald-950/40 text-emerald-700 dark:text-emerald-300 border border-emerald-200 dark:border-emerald-800 rounded-xl text-xs font-bold">
                  <FleetIcons.Check className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400" />
                  <span>{t('technician.work_orders.completed_tested')}</span>
                </div>
                {order.status === 'closed' && (
                  <span className="text-[11px] font-semibold text-slate-500 dark:text-zinc-400 bg-slate-100 dark:bg-zinc-800 border border-slate-200 dark:border-zinc-700 px-2.5 py-1.5 rounded-xl">
                    {t('ag.technician.techworkorderdetailpage.archived_by_depot', 'Archived by Depot')}
                  </span>
                )}
              </div>
            )}
          </div>
        </div>

        {/* Stepper Visualization */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 min-w-0">
          {steps.map((s) => (
            <div
              key={s.key}
              className={`p-3.5 rounded-xl border transition-all min-w-0 ${
                s.active
                  ? 'border-blue-500 bg-blue-50/50 dark:bg-blue-950/20'
                  : s.done
                  ? 'border-emerald-200 dark:border-emerald-800/60 bg-emerald-50/30 dark:bg-emerald-950/10'
                  : 'border-slate-200 dark:border-zinc-800 bg-slate-50/50 dark:bg-zinc-900/40 opacity-60'
              }`}
            >
              <div className="flex items-center justify-between">
                <span className="text-xs font-bold text-slate-800 dark:text-zinc-200 truncate">{s.label}</span>
                {s.done ? (
                  <FleetIcons.Check className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400 shrink-0" />
                ) : s.active ? (
                  <span className="w-2 h-2 rounded-full bg-blue-500 animate-pulse shrink-0"></span>
                ) : (
                  <span className="w-2 h-2 rounded-full border border-slate-300 dark:border-zinc-600 shrink-0"></span>
                )}
              </div>
              {s.time ? (
                <p className="text-[11px] font-medium text-slate-500 dark:text-zinc-400 mt-1">
                  {new Date(s.time).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                </p>
              ) : s.done ? (
                <p className="text-[10px] text-slate-400 dark:text-zinc-500 mt-1 italic">
                  {t('ag.technician.techworkorderdetailpage.recorded', 'Recorded')}
                </p>
              ) : (
                <p className="text-[10px] text-slate-400 dark:text-zinc-500 mt-1">
                  {t('ag.technician.techworkorderdetailpage.pending_arrival', 'Pending arrival')}
                </p>
              )}
            </div>
          ))}
        </div>
      </div>

      {/* Main Content Grid: 2 Columns */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 min-w-0 w-full">
        {/* Main work-order detail */}
        <div className="space-y-6 min-w-0 max-w-full">
          {/* Issue & Symptoms Card */}
          <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-5 sm:p-6 shadow-sm space-y-4 overflow-hidden min-w-0">
            <div className="flex flex-wrap items-center justify-between border-b border-slate-100 dark:border-zinc-800 pb-3 gap-2.5 min-w-0">
              <h3 className="text-sm font-black text-slate-900 dark:text-white uppercase tracking-wider flex items-center gap-2 shrink-0">
                <FleetIcons.Document className="w-4 h-4 text-blue-500 shrink-0" />
                <span>{t('technician.work_orders.issue_symptoms')}</span>
              </h3>
              <div className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-blue-50 dark:bg-blue-950/40 border border-blue-200 dark:border-blue-800/60 text-xs text-slate-600 dark:text-zinc-300 max-w-full min-w-0">
                <span className="text-slate-500 dark:text-zinc-400 font-semibold shrink-0">{t('ag.technician.techworkorderdetailpage.category', 'Category:')}</span>
                <span className="font-bold text-blue-600 dark:text-blue-400 break-words [overflow-wrap:anywhere] min-w-0">
                  {order.issue_category || t('technician.hardware_issue', 'Hardware Issue')}
                </span>
              </div>
            </div>

            <div className="space-y-3 text-xs min-w-0">
              <div className="min-w-0">
                <span className="font-bold text-slate-700 dark:text-zinc-300">{t('technician.work_orders.reported_problem')}</span>
                <div className="mt-1 p-3.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 text-slate-800 dark:text-zinc-200 whitespace-pre-wrap leading-relaxed break-words [overflow-wrap:anywhere] max-w-full">
                  {order.description || t('technician.no_desc_provided', 'No detailed description provided by requester.')}
                </div>
              </div>

              {order.instructions && (
                <div className="min-w-0">
                  <span className="font-bold text-amber-700 dark:text-amber-400">
                    {t('ag.technician.techworkorderdetailpage.dispatcher_supervisor_instructions', 'Dispatcher / Supervisor Instructions:')}
                  </span>
                  <div className="mt-1 p-3.5 rounded-xl bg-amber-50/60 dark:bg-amber-950/20 border border-amber-200 dark:border-amber-800 text-amber-900 dark:text-amber-200 whitespace-pre-wrap leading-relaxed font-medium break-words [overflow-wrap:anywhere] max-w-full">
                    {order.instructions}
                  </div>
                </div>
              )}
            </div>
          </div>

          {/* Resolution Card (if resolved) */}
          {order.resolution_notes && (
            <div className="bg-emerald-50/40 dark:bg-emerald-950/20 border border-emerald-200 dark:border-emerald-800 rounded-2xl p-5 sm:p-6 shadow-sm space-y-3 overflow-hidden min-w-0">
              <div className="flex flex-wrap items-center justify-between border-b border-emerald-200/60 dark:border-emerald-800 pb-3 gap-2">
                <h3 className="text-sm font-black text-emerald-800 dark:text-emerald-300 uppercase tracking-wider flex items-center gap-2 shrink-0">
                  <FleetIcons.Check className="w-4 h-4 text-emerald-600 dark:text-emerald-400 shrink-0" />
                  <span>{t('technician.work_orders.resolution_record')}</span>
                </h3>
                {order.resolved_at && (
                  <span className="text-xs font-medium text-emerald-700 dark:text-emerald-400 shrink-0">
                    {t('ag.technician.techworkorderdetailpage.resolved', 'Resolved')} {new Date(order.resolved_at).toLocaleString()}
                  </span>
                )}
              </div>
              <div className="text-xs text-slate-800 dark:text-zinc-200 whitespace-pre-wrap leading-relaxed p-3.5 bg-white dark:bg-zinc-900 rounded-xl border border-emerald-100 dark:border-emerald-900 break-words [overflow-wrap:anywhere] max-w-full">
                {order.resolution_notes}
              </div>
            </div>
          )}

          {/* Client Feedback & Performance Rating Card (if rated) */}
          {Boolean(order.rating) && (
            <div className="bg-amber-50/40 dark:bg-amber-950/20 border border-amber-200 dark:border-amber-900/50 rounded-2xl p-5 sm:p-6 shadow-sm space-y-4 overflow-hidden min-w-0">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between border-b border-amber-200/60 dark:border-amber-900/40 pb-3 gap-2">
                <div className="flex items-center gap-2">
                  <div className="p-1.5 rounded-lg bg-amber-100 dark:bg-amber-900/40 text-amber-600 dark:text-amber-400">
                    <FleetIcons.Star className="w-5 h-5 fill-amber-400 text-amber-400" />
                  </div>
                  <div>
                    <h3 className="text-sm font-black text-amber-900 dark:text-amber-300 uppercase tracking-wider">
                      {t('ag.technician.techworkorderdetailpage.client_performance_review', 'Client Performance Review')}
                    </h3>
                    <p className="text-[11px] text-amber-700 dark:text-amber-400 font-medium">
                      {t('ag.technician.techworkorderdetailpage.verified_customer_feedback_on_ticket_resolut', 'Verified customer feedback on ticket resolution')}
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-1.5 bg-white dark:bg-zinc-900 px-3 py-1.5 rounded-xl border border-amber-200 dark:border-amber-800 shadow-xs self-start sm:self-auto">
                  <div className="flex items-center gap-0.5">
                    {[1, 2, 3, 4, 5].map((star) => (
                      <FleetIcons.Star
                        key={star}
                        className={`w-4 h-4 ${
                          star <= order.rating
                            ? 'text-amber-400 fill-amber-400'
                            : 'text-slate-200 dark:text-zinc-700'
                        }`}
                      />
                    ))}
                  </div>
                  <span className="text-sm font-black text-slate-800 dark:text-white ml-1">
                    {order.rating}.0
                  </span>
                  <span className="text-xs text-slate-400">/ 5</span>
                </div>
              </div>

              {order.rating_comment && (
                <div className="text-xs text-slate-800 dark:text-zinc-200 whitespace-pre-wrap leading-relaxed p-3.5 bg-white dark:bg-zinc-900 rounded-xl border border-amber-100 dark:border-zinc-800 break-words [overflow-wrap:anywhere] max-w-full italic">
                  "{order.rating_comment}"
                </div>
              )}

              {Array.isArray(order.rating_tags) && order.rating_tags.length > 0 && (
                <div className="flex flex-wrap gap-1.5 pt-1">
                  {order.rating_tags.map((tag, idx) => (
                    <span
                      key={idx}
                      className="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg text-xs font-semibold bg-amber-100/70 dark:bg-amber-900/30 text-amber-800 dark:text-amber-300 border border-amber-200 dark:border-amber-800/60"
                    >
                      <FleetIcons.Check className="w-3 h-3 text-amber-600 dark:text-amber-400" />
                      {tag}
                    </span>
                  ))}
                </div>
              )}

              {order.rated_at && (
                <p className="text-[11px] text-slate-400 dark:text-zinc-500 pt-1">
                  {t('ag.technician.techworkorderdetailpage.submitted_on', 'Submitted on')} {new Date(order.rated_at).toLocaleString()}
                </p>
              )}
            </div>
          )}

          {/* Activity Logs & Audit History */}
          <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-5 sm:p-6 shadow-sm space-y-4 overflow-hidden min-w-0">
            <h3 className="text-sm font-black text-slate-900 dark:text-white uppercase tracking-wider flex items-center gap-2">
              <FleetIcons.Clock className="w-4 h-4 text-indigo-500 shrink-0" />
              <span>{t('technician.work_orders.audit_trail')}</span>
            </h3>

            {Array.isArray(order.activityLogs) && order.activityLogs.length > 0 ? (
              <div className="divide-y divide-slate-100 dark:divide-zinc-800">
                {order.activityLogs.map((log) => (
                  <div key={log.id} className="py-2.5 first:pt-0 last:pb-0 flex items-start justify-between gap-3 text-xs min-w-0">
                    <div className="space-y-0.5 min-w-0">
                      <p className="font-bold text-slate-800 dark:text-zinc-200 break-words [overflow-wrap:anywhere]">
                        {log.description || log.action || 'Activity recorded'}
                      </p>
                      {log.causer_name && (
                        <p className="text-[11px] text-slate-400 truncate">
                          {t('ag.technician.techworkorderdetailpage.by', 'by')} <strong className="text-slate-600 dark:text-zinc-400">{log.causer_name}</strong>
                        </p>
                      )}
                    </div>
                    <span className="text-[11px] font-mono text-slate-400 shrink-0">
                      {new Date(log.createdAt || log.created_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </span>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-xs text-slate-400 py-4 text-center">
                {t('ag.technician.techworkorderdetailpage.initial_dispatch_logged', 'Initial dispatch logged.')}
              </p>
            )}
          </div>
        </div>

        {/* Supporting information packs into a compact grid on desktop. */}
        <div className="grid grid-cols-1 gap-4 content-start min-w-0 max-w-full">
          {/* Vehicle Information */}
          <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-5 shadow-sm space-y-4 overflow-hidden min-w-0">
            <div className="flex items-center gap-2.5 border-b border-slate-100 dark:border-zinc-800 pb-3">
              <span className="w-8 h-8 rounded-xl bg-blue-50 dark:bg-blue-950/40 text-blue-600 dark:text-blue-400 flex items-center justify-center font-bold shrink-0">
                <FleetIcons.Bus className="w-4 h-4" />
              </span>
              <div className="min-w-0">
                <h3 className="text-xs font-black text-slate-900 dark:text-white uppercase tracking-wider truncate">
                  {t('ag.technician.techworkorderdetailpage.target_vehicle', 'Target Vehicle')}
                </h3>
                <span className="text-[11px] text-slate-400 truncate block">{t('technician.work_orders.transit_assignment')}</span>
              </div>
            </div>

            <div className="space-y-2.5 text-xs">
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0 gap-2">
                <span className="text-slate-500 font-medium shrink-0">{t('technician.work_orders.bus_registration')}</span>
                <strong className="text-sm font-mono font-black text-slate-900 dark:text-white truncate">
                  {busRegistration}
                </strong>
              </div>

              {order.vehicle?.model && (
                <div className="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0 gap-2">
                  <span className="text-slate-500 font-medium shrink-0">{t('technician.work_orders.chassis_model')}</span>
                  <strong className="text-slate-800 dark:text-zinc-200 truncate">{order.vehicle.model}</strong>
                </div>
              )}

              {order.organization?.name && (
                <div className="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0 gap-2">
                  <span className="text-slate-500 font-medium shrink-0">{t('technician.work_orders.company', 'Company / Organization')}</span>
                  <strong className="text-slate-800 dark:text-zinc-200 truncate">{order.organization.name}</strong>
                </div>
              )}

              {vehicle.vehicle_type && (
                <div className="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0 gap-2">
                  <span className="text-slate-500 font-medium shrink-0">{t('technician.work_orders.vehicle_type', 'Vehicle Type')}</span>
                  <strong className="text-slate-800 dark:text-zinc-200 truncate">{vehicle.vehicle_type}</strong>
                </div>
              )}

              {fleet?.name && (
                <div className="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0 gap-2">
                  <span className="text-slate-500 font-medium shrink-0">{t('technician.work_orders.operating_fleet', 'Operating Fleet')}</span>
                  <strong className="text-slate-800 dark:text-zinc-200 truncate">{fleet.name}</strong>
                </div>
              )}

              {fleet?.fleet_type && (
                <div className="flex items-center justify-between p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0 gap-2">
                  <span className="text-slate-500 font-medium shrink-0">{t('technician.work_orders.fleet_type', 'Fleet Type')}</span>
                  <strong className="text-slate-800 dark:text-zinc-200 truncate">{fleet.fleet_type}</strong>
                </div>
              )}

              {(vehicle.assigned_route || (vehicle.source && vehicle.destination)) && (
                <div className="p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0">
                  <span className="text-slate-500 font-medium">{t('technician.work_orders.assigned_route', 'Assigned Route')}</span>
                  <p className="mt-0.5 font-bold text-slate-800 dark:text-zinc-200 break-words">
                    {vehicle.assigned_route || `${vehicle.source} → ${vehicle.destination}`}
                  </p>
                </div>
              )}

              {(vehicle.vin || vehicle.chassis_number) && (
                <div className="p-2.5 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 min-w-0">
                  <span className="text-slate-500 font-medium">{t('technician.work_orders.vin_chassis', 'VIN / Chassis')}</span>
                  <p className="mt-0.5 font-mono font-bold text-slate-800 dark:text-zinc-200 break-all">
                    {vehicle.vin || vehicle.chassis_number}
                  </p>
                </div>
              )}
            </div>
          </div>

          {/* Depot & Yard Location */}
          <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-5 shadow-sm space-y-4 overflow-hidden min-w-0">
            <div className="flex items-center gap-2.5 border-b border-slate-100 dark:border-zinc-800 pb-3">
              <span className="w-8 h-8 rounded-xl bg-amber-50 dark:bg-amber-950/40 text-amber-600 dark:text-amber-400 flex items-center justify-center font-bold shrink-0">
                <FleetIcons.Pin className="w-4 h-4 text-amber-500" />
              </span>
              <div className="min-w-0">
                <h3 className="text-xs font-black text-slate-900 dark:text-white uppercase tracking-wider truncate">
                  {t('ag.technician.techworkorderdetailpage.depot_location', 'Depot Location')}
                </h3>
                <span className="text-[11px] text-slate-400 truncate block">{t('technician.work_orders.field_site')}</span>
              </div>
            </div>

            <div className="space-y-3 text-xs">
              <div className="min-w-0">
                <span className="text-slate-500 font-medium">{t('technician.work_orders.depot_name')}</span>
                <p className="mt-0.5 font-bold text-slate-900 dark:text-white text-sm break-words [overflow-wrap:anywhere]">
                  {depotName}
                </p>
              </div>

              {depotAddress && (
                <div className="min-w-0">
                  <span className="text-slate-500 font-medium">{t('technician.work_orders.full_address', 'Full Address')}</span>
                  <p className="mt-0.5 font-semibold text-slate-800 dark:text-zinc-200 leading-relaxed break-words [overflow-wrap:anywhere]">
                    {depotAddress}
                  </p>
                </div>
              )}

              {hasDepotCoordinates && (
                <p className="font-mono text-[11px] text-slate-400 dark:text-zinc-500">
                  {depotLatitude.toFixed(6)}, {depotLongitude.toFixed(6)}
                </p>
              )}

              {order.eta && (
                <div className="min-w-0">
                  <span className="text-slate-500 font-medium">{t('technician.work_orders.eta_label')}</span>
                  <p className="mt-0.5 font-bold text-blue-600 dark:text-blue-400 truncate">
                    {order.eta}
                  </p>
                </div>
              )}

              <div className="overflow-hidden rounded-xl border border-slate-200 dark:border-zinc-700 bg-slate-100 dark:bg-zinc-800">
                <iframe
                  title={t('technician.work_orders.depot_map', 'Exact depot location map')}
                  src={mapEmbedHref}
                  className="w-full h-56 border-0"
                  loading="lazy"
                  referrerPolicy="no-referrer-when-downgrade"
                  allowFullScreen
                />
              </div>

              <a
                href={mapHref}
                target="_blank"
                rel="noopener noreferrer"
                className="w-full inline-flex items-center justify-center gap-2 px-3 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-bold shadow-sm transition-colors"
              >
                <FleetIcons.Map className="w-3.5 h-3.5" />
                <span>{t('technician.work_orders.open_maps')}</span>
              </a>
            </div>
          </div>

          {/* Fleet & Depot Operations Contacts */}
          {(depotOperator || fleet?.contact_person || depot.contact_person) && (
            <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-5 shadow-sm space-y-4 overflow-hidden min-w-0">
              <div className="flex items-center gap-2.5 border-b border-slate-100 dark:border-zinc-800 pb-3">
                <span className="w-8 h-8 rounded-xl bg-indigo-50 dark:bg-indigo-950/40 text-indigo-600 dark:text-indigo-400 flex items-center justify-center font-bold shrink-0">
                  <FleetIcons.Profile className="w-4 h-4" />
                </span>
                <div className="min-w-0">
                  <h3 className="text-xs font-black text-slate-900 dark:text-white uppercase tracking-wider truncate">
                    {t('technician.work_orders.operations_contacts', 'Operations Contacts')}
                  </h3>
                  <span className="text-[11px] text-slate-400 truncate block">
                    {t('technician.work_orders.operator_and_fleet_contact', 'Depot operator and fleet coordination')}
                  </span>
                </div>
              </div>

              <div className="space-y-3 text-xs">
                {(depotOperator || depot.contact_person) && (
                  <div className="p-3 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 space-y-1 min-w-0">
                    <span className="text-slate-500 font-medium">{t('technician.work_orders.depot_operator', 'Depot Operator')}</span>
                    <p className="font-bold text-slate-900 dark:text-white break-words">
                      {depotOperator?.name || depot.contact_person}
                    </p>
                    {(depotOperator?.phone || depot.contact_phone) && (
                      <a
                        href={`tel:${depotOperator?.phone || depot.contact_phone}`}
                        className="inline-flex items-center gap-1.5 font-bold text-blue-600 dark:text-blue-400 hover:underline"
                      >
                        <FleetIcons.Phone className="w-3.5 h-3.5" />
                        {depotOperator?.phone || depot.contact_phone}
                      </a>
                    )}
                  </div>
                )}

                {fleet?.contact_person && (
                  <div className="p-3 rounded-xl bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 space-y-1 min-w-0">
                    <span className="text-slate-500 font-medium">{t('technician.work_orders.fleet_contact', 'Fleet Contact')}</span>
                    <p className="font-bold text-slate-900 dark:text-white break-words">
                      {fleet.contact_person}{fleet.designation ? ` - ${fleet.designation}` : ''}
                    </p>
                    {fleet.phone && (
                      <a
                        href={`tel:${fleet.phone}`}
                        className="inline-flex items-center gap-1.5 font-bold text-blue-600 dark:text-blue-400 hover:underline"
                      >
                        <FleetIcons.Phone className="w-3.5 h-3.5" />
                        {fleet.phone}
                      </a>
                    )}
                    {fleet.email && (
                      <a href={`mailto:${fleet.email}`} className="block font-mono text-slate-600 dark:text-zinc-300 hover:text-blue-600 break-all">
                        {fleet.email}
                      </a>
                    )}
                  </div>
                )}

                {depot.emergency_phone && (
                  <div className="flex items-center justify-between gap-2 px-3 py-2 rounded-xl bg-red-50 dark:bg-red-950/20 border border-red-200 dark:border-red-900/60">
                    <span className="font-semibold text-red-700 dark:text-red-400">{t('technician.work_orders.emergency_contact', 'Depot Emergency')}</span>
                    <a href={`tel:${depot.emergency_phone}`} className="font-bold text-red-700 dark:text-red-400 hover:underline">
                      {depot.emergency_phone}
                    </a>
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Requesting Tenant Contact */}
          {order.requestedBy && (
            <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-5 shadow-sm space-y-4 overflow-hidden min-w-0">
              <div className="flex items-center gap-2.5 border-b border-slate-100 dark:border-zinc-800 pb-3">
                <span className="w-8 h-8 rounded-xl bg-purple-50 dark:bg-purple-950/40 text-purple-600 dark:text-purple-400 flex items-center justify-center font-bold shrink-0">
                  <FleetIcons.Phone className="w-4 h-4 text-purple-500" />
                </span>
                <div className="min-w-0">
                  <h3 className="text-xs font-black text-slate-900 dark:text-white uppercase tracking-wider truncate">
                    {t('ag.technician.techworkorderdetailpage.depot_contact', 'Depot Contact')}
                  </h3>
                  <span className="text-[11px] text-slate-400 truncate block">{t('technician.work_orders.requester_onsite')}</span>
                </div>
              </div>

              <div className="space-y-2 text-xs">
                <div className="min-w-0">
                  <span className="text-slate-500 font-medium">{t('common.name')}:</span>
                  <p className="font-bold text-slate-900 dark:text-white truncate">{order.requestedBy.name}</p>
                </div>

                {order.requestedBy.phone && (
                  <div className="min-w-0">
                    <span className="text-slate-500 font-medium">{t('common.phone')}:</span>
                    <p>
                      <a
                        href={`tel:${order.requestedBy.phone}`}
                        className="font-bold text-blue-600 hover:underline flex items-center gap-1.5 mt-0.5 truncate"
                      >
                        <FleetIcons.Phone className="w-3.5 h-3.5 text-blue-500 shrink-0" />
                        <span className="truncate">{order.requestedBy.phone}</span>
                      </a>
                    </p>
                  </div>
                )}

                {order.requestedBy.email && (
                  <div className="min-w-0">
                    <span className="text-slate-500 font-medium">{t('common.email')}:</span>
                    <p>
                      <a
                        href={`mailto:${order.requestedBy.email}`}
                        className="font-mono text-slate-700 dark:text-zinc-300 hover:text-blue-600 break-all mt-0.5 block"
                      >
                        {order.requestedBy.email}
                      </a>
                    </p>
                  </div>
                )}
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Resolution Notes Modal */}
      {isResolveModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-xs animate-in fade-in duration-150">
          <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl w-full max-w-lg p-6 shadow-2xl space-y-4">
            <div className="flex items-center justify-between border-b border-slate-100 dark:border-zinc-800 pb-3">
              <div className="flex items-center gap-2.5">
                <span className="w-8 h-8 rounded-xl bg-emerald-50 dark:bg-emerald-950/40 text-emerald-600 dark:text-emerald-400 flex items-center justify-center font-bold">
                  <FleetIcons.Check className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                </span>
                <div>
                  <h3 className="text-sm font-black text-slate-900 dark:text-white">
                    {t('ag.technician.techworkorderdetailpage.submit_work_order_resolution', 'Submit Work Order Resolution')}
                  </h3>
                  <p className="text-[11px] font-mono text-slate-400">
                    {order.code} {t('ag.technician.techworkorderdetailpage.vehicle', '· Vehicle')} {order.bus_number || 'N/A'}
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setIsResolveModalOpen(false)}
                className="text-slate-400 hover:text-slate-600 dark:hover:text-zinc-200 p-1 rounded-lg"
              >
                <FleetIcons.Close className="w-4 h-4" />
              </button>
            </div>

            <form onSubmit={handleConfirmResolve} className="space-y-4">
              <div>
                <label className="block text-xs font-bold text-slate-700 dark:text-zinc-300 mb-1.5">
                  {t('ag.technician.techworkorderdetailpage.resolution_notes_and_fix_applied', 'Resolution Notes & Fix Applied')} <span className="text-red-500">*</span>
                </label>
                <textarea
                  rows={4}
                  required
                  value={resolutionNotes}
                  onChange={(e) => setResolutionNotes(e.target.value)}
                  placeholder={t('ag.technician.techworkorderdetailpage.describe_diagnosis_and_repair_performed_e_g_', 'Describe diagnosis and repair performed (e.g. Replaced power connector, verified boot sequence, display telemetry broadcasting live).')}
                  className="w-full px-3.5 py-2.5 bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700 rounded-xl text-xs text-slate-900 dark:text-white placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-emerald-500/20 focus:border-emerald-500"
                />
              </div>

              <div className="flex items-center justify-end gap-2 pt-3 border-t border-slate-100 dark:border-zinc-800">
                <button
                  type="button"
                  onClick={() => setIsResolveModalOpen(false)}
                  className="px-4 py-2 rounded-xl border border-slate-200 dark:border-zinc-700 text-xs font-bold text-slate-600 dark:text-zinc-300 hover:bg-slate-100 dark:hover:bg-zinc-800 transition-colors"
                >
                  {t('ag.technician.techworkorderdetailpage.cancel', 'Cancel')}
                </button>
                <button
                  type="submit"
                  disabled={actionLoading}
                  className="px-5 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold shadow-sm shadow-emerald-600/20 transition-all disabled:opacity-50 flex items-center gap-1.5"
                >
                  {actionLoading ? (
                    <>
                      <span className="w-3 h-3 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                      <span>{t('common.submitting')}</span>
                    </>
                  ) : (
                    <>
                      <FleetIcons.Check className="w-3.5 h-3.5 text-white" />
                      <span>{t('technician.work_orders.submit_resolution')}</span>
                    </>
                  )}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default TechWorkOrderDetailPage;
