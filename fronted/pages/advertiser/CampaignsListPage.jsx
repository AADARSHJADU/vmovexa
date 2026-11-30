import { translateCampaignLabel } from '../../utils/campaignTranslations';
import { CampaignGeofenceSummary } from '../../components/campaign/CampaignGeofence';
import React, { useState, useMemo, useEffect } from 'react';
import { Link, useNavigate, useLocation } from 'react-router-dom';
import toast from 'react-hot-toast';
import { useTranslation } from '../../hooks/useTranslation';
import { useAdvertiserRole } from '../../hooks/advertiser/useAdvertiserRole';

import { Pagination } from '../../components/ui/Pagination';
import { RefreshButton } from '../../components/ui/RefreshButton';
import { ViewModeToggle } from '../../components/ui/ViewModeToggle';
import Breadcrumb from '../../components/ui/Breadcrumb';
import { FleetIcons } from '../../components/FleetIcons';
import {
  IconEye,
  IconEdit,
  IconCheckCircle,
  IconCreditCard,
  IconPlay,
  IconPause,
  IconStop,
  IconBarChart,
  IconUser,
  IconVideo,
  IconDocument,
  IconImage,
  IconLink,
  IconQrCode,
  IconScreen,
  IconMegaphone,
  IconTrash,
  IconPhone,
  IconMail,
} from '../../components/ui/CampaignIcons';

const statusColors = {
  Running: 'bg-emerald-50 dark:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 border border-emerald-200 dark:border-emerald-900/60',
  Approved: 'bg-blue-50 dark:bg-blue-950/40 text-blue-700 dark:text-blue-400 border border-blue-200 dark:border-blue-900/60 font-bold',
  'Under Review': 'bg-amber-50 dark:bg-amber-950/40 text-amber-700 dark:text-amber-400 border border-amber-200 dark:border-amber-900/60',
  Scheduled: 'bg-indigo-50 dark:bg-indigo-950/40 text-indigo-700 dark:text-indigo-400 border border-indigo-200 dark:border-indigo-900/60',
  Paused: 'bg-orange-50 dark:bg-orange-950/40 text-orange-700 dark:text-orange-400 border border-orange-200 dark:border-orange-900/60',
  Completed: 'bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-400 border border-slate-200 dark:border-zinc-700',
  Draft: 'bg-zinc-100 dark:bg-zinc-800 text-zinc-600 dark:text-zinc-400 border border-zinc-200 dark:border-zinc-700',
};

const tabs = ['All', 'Approved', 'Running', 'Scheduled', 'Completed', 'Paused'];

export const CampaignsListPage = () => {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const location = useLocation();

  const {
    user,
    campaigns: rtkCampaigns,
    loadCampaigns,
    startCampaign,
    stopCampaign,
    endCampaign,
    deleteCampaign,
    verifyCampaign,
    canCreateCampaign,
    canEditCampaign,
    canDeleteCampaign,
    canVerifyCampaign,
    canPayCampaign,
  } = useAdvertiserRole();

  const isSuperAdmin = user?.role === 'ROLE-SUPER-ADMIN' || user?.role?.code === 'ROLE-SUPER-ADMIN' || user?.clearance === 'ROOT';
  const basePath = location.pathname.startsWith('/superadmin') ? '/superadmin/advertiser' : '/advertiser';

  const [refreshing, setRefreshing] = useState(false);
  const [verifyingId, setVerifyingId] = useState(null);

  const handleRefresh = async () => {
    setRefreshing(true);
    try {
      await loadCampaigns({ ownerType: 'advertiser' });
      toast.success(t("campaign_extra.campaigns_list_refreshed", "Campaigns list refreshed"));
    } catch (err) {
      toast.error(err?.message || t("campaign_extra.failed_to_refresh_campaigns", "Failed to refresh campaigns"));
    } finally {
      setRefreshing(false);
    }
  };

  useEffect(() => {
    loadCampaigns({ ownerType: 'advertiser' }).catch(() => {});
  }, [loadCampaigns]);

  const handleStart = async (campId) => {
    try {
      const res = await startCampaign(campId);
      const count = res?.mqttDispatched ?? res?.dataValues?.mqttDispatched;
      if (typeof count === 'number') {
        toast.success(t("campaign_extra.campaign_started_dispatched_to_v0_device_s_via_mqtt", "Campaign started! Dispatched to {{v0}} device(s) via MQTT", { v0: count }));
      } else {
        toast.success(t("campaign_extra.campaign_started_ad_is_live_on_screens", "Campaign started! Ad is live on screens"));
      }
      await loadCampaigns({ ownerType: 'advertiser' }).catch(() => {});
    } catch (e) {
      toast.error(e?.message || t("campaign_extra.failed_to_start_campaign", "Failed to start campaign"));
    }
  };

  const handlePause = async (campId) => {
    try {
      await toast.promise(stopCampaign(campId), {
        loading: t("campaign_extra.pausing_broadcast", "Pausing broadcast..."),
        success: t("campaign_extra.campaign_paused", "Campaign paused"),
        error: (e) => e?.message || t("campaign_extra.failed_to_pause_campaign", "Failed to pause campaign"),
      });
      await loadCampaigns({ ownerType: 'advertiser' }).catch(() => {});
    } catch (_) {}
  };

  const handleEnd = async (campId) => {
    if (!window.confirm(t("campaign_extra.are_you_sure_you_want_to_end_this_campaign_broadcast_will_be_permanently_stopped", "Are you sure you want to end this campaign? Broadcast will be permanently stopped."))) return;
    try {
      await toast.promise(endCampaign(campId), {
        loading: t("campaign_extra.ending_campaign_broadcast", "Ending campaign broadcast..."),
        success: t("campaign_extra.campaign_ended", "Campaign ended"),
        error: (e) => e?.message || t("campaign_extra.failed_to_end_campaign", "Failed to end campaign"),
      });
      await loadCampaigns({ ownerType: 'advertiser' }).catch(() => {});
    } catch (_) {}
  };

  // Map real backend RTK campaigns to view model (empty if none exist in DB)
  const campaigns = useMemo(() => {
    if (Array.isArray(rtkCampaigns) && rtkCampaigns.length > 0) {
      return rtkCampaigns
        .filter((c) => {
          // Strictly exclude government campaigns from advertiser campaign list
          const isGov = c.owner_type === 'government' || c.type === 'government_psa' || Boolean(c.government_agency_id) || Boolean(c.agency);
          return !isGov;
        })
        .map((c) => {
        let pb = null;
        if (c.payment_breakdown) {
          pb = typeof c.payment_breakdown === 'string'
            ? (() => { try { return JSON.parse(c.payment_breakdown); } catch (_) { return null; } })()
            : c.payment_breakdown;
        }
        const totalAmount = Number(pb?.totalAmount ?? c.budget ?? 0);

        return {
          id: c.code || `CMP-${c.id}`,
          dbId: c.id,
          name: c.title || c.name || 'Untitled Campaign',
          brandName: c.brand_name || c.advertiser?.company_name || c.category || 'Commercial Ad',
          clientName: c.client_name || '',
          clientCompany: c.client_company || '',
          clientPhone: c.client_phone || '',
          clientEmail: c.client_email || '',
          status: c.status === 'live' ? 'Running' : c.status === 'paused' ? 'Paused' : c.status === 'pending_approval' ? 'Under Review' : c.status === 'approved' ? (c.schedule_status === 'outside_window' ? 'Scheduled' : 'Approved') : (c.status === 'rejected' ? 'Rejected' : c.status === 'completed' ? 'Completed' : 'Draft'),
          rawStatus: c.status,
          startDate: c.start_date || '—',
          endDate: c.end_date || '—',
          budget: totalAmount,
          totalAmount: totalAmount,
          totalScreens: c.targets?.reduce((acc, t) => acc + (t.screens_count || 0), 0) || 0,
        impressions: c.impressions_delivered || 0,
        cities: c.delivery_mode === 'geofence' ? c.geofences?.length || 0 : c.targets?.length || (c.targets?.[0]?.city ? 1 : 0),
        thumbnail: c.media?.[0]?.file_url || '',
        mediaType: c.media?.[0]?.media_type || '',
        qrCode: c.qrCodes?.[0]?.code || '',
        fleetOperators: c.targets?.map(t => t.fleet_name).filter(Boolean) || [],
        paymentStatus: c.payment_status === 'paid' ? 'Paid' : (c.payment_status === 'pending' ? 'Processing' : 'Unpaid'),
        paymentToken: c.payment_token || c.id,
        payment: c.payment || null,
        paymentMode: c.payment?.payment_mode || null,
        offlineMethod: c.payment?.offline_method || null,
        raw: c,
      };
    });
  }
    return [];
  }, [rtkCampaigns]);

  // Filters & State
  const [activeTab, setActiveTab] = useState('All');
  const [search, setSearch] = useState('');
  const [sortBy, setSortBy] = useState('Recent');
  const [viewMode, setViewMode] = useState('card'); // 'card' | 'table'
  const [selectedCampaignForPayment, setSelectedCampaignForPayment] = useState(null);
  const [openMenuId, setOpenMenuId] = useState(null);

  // Pagination State
  const [currentPage, setCurrentPage] = useState(1);
  const [itemsPerPage, setItemsPerPage] = useState(6);

  // Close dropdown on outside click
  useEffect(() => {
    const handleOutsideClick = () => setOpenMenuId(null);
    window.addEventListener('click', handleOutsideClick);
    return () => window.removeEventListener('click', handleOutsideClick);
  }, []);

  const tabCounts = useMemo(() => {
    return tabs.reduce((acc, tab) => {
      acc[tab] = tab === 'All' ? campaigns.length : campaigns.filter(c => c.status === tab).length;
      return acc;
    }, {});
  }, [campaigns]);

  const filteredCampaigns = useMemo(() => {
    let list = campaigns.filter(c => {
      const q = search.toLowerCase();
      const matchSearch =
        (c.raw?.geofences || []).some((f) => `${f.label || ''} ${f.address || ''}`.toLowerCase().includes(q)) ||
        String(c.name || '').toLowerCase().includes(q) ||
        String(c.brandName || '').toLowerCase().includes(q) ||
        String(c.clientName || '').toLowerCase().includes(q) ||
        String(c.clientCompany || '').toLowerCase().includes(q) ||
        String(c.clientPhone || '').toLowerCase().includes(q) ||
        String(c.clientEmail || '').toLowerCase().includes(q) ||
        String(c.id || '').toLowerCase().includes(q);
      const matchTab = activeTab === 'All' || c.status === activeTab;
      return matchSearch && matchTab;
    });

    if (sortBy === 'Name') {
      list.sort((a, b) => a.name.localeCompare(b.name));
    } else if (sortBy === 'Budget-High') {
      list.sort((a, b) => b.budget - a.budget);
    } else if (sortBy === 'Budget-Low') {
      list.sort((a, b) => a.budget - b.budget);
    } else if (sortBy === 'Screens') {
      list.sort((a, b) => b.totalScreens - a.totalScreens);
    }
    return list;
  }, [campaigns, search, activeTab, sortBy]);

  // Pagination Math
  const totalItems = filteredCampaigns.length;
  const totalPages = Math.ceil(totalItems / itemsPerPage) || 1;
  const startIndex = (currentPage - 1) * itemsPerPage;
  const endIndex = Math.min(startIndex + itemsPerPage, totalItems);
  const paginatedCampaigns = filteredCampaigns.slice(startIndex, endIndex);

  const handleTabChange = (tab) => {
    setActiveTab(tab);
    setCurrentPage(1);
  };

  const handleSearchChange = (e) => {
    setSearch(e.target.value);
    setCurrentPage(1);
  };

  const handleVerify = async (campId) => {
    if (verifyingId) return;
    setVerifyingId(campId);
    try {
      await toast.promise(verifyCampaign(campId), {
        loading: t("campaign_extra.verifying_campaign_issuing_checkout_token", "Verifying campaign & issuing checkout token..."),
        success: t("campaign_extra.campaign_approved_payment_link_queued_in_cron_job_for_customer_delivery", "Campaign approved! Payment link queued in cron job for customer delivery."),
        error: (e) => e?.message || t("campaign_extra.verification_failed", "Verification failed"),
      });
      await loadCampaigns().catch(() => {});
    } catch (_) {
    } finally {
      setVerifyingId(null);
    }
  };

  const handleDelete = async (campaign) => {
    if (!window.confirm(t("campaign_extra.are_you_sure_you_want_to_delete_campaign_v0_this_action_cannot_be_undone", "Are you sure you want to delete campaign \"{{v0}}\"? This action cannot be undone.", { v0: campaign.name }))) return;
    try {
      await toast.promise(deleteCampaign(campaign.dbId || campaign.id), {
        loading: t("campaign_extra.deleting_campaign", "Deleting campaign..."),
        success: t("campaign_extra.campaign_deleted_successfully", "Campaign deleted successfully"),
        error: (e) => e?.message || t("campaign_extra.failed_to_delete_campaign", "Failed to delete campaign"),
      });
      await loadCampaigns().catch(() => {});
    } catch (_) {}
  };

  return (
    <div className="w-full space-y-6 pb-12">

      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-200 dark:border-zinc-800 pb-4">
        <div>
          <Breadcrumb
            items={[
              {
                label: isSuperAdmin ? t('nav.superadmin', 'SuperAdmin') : t('roles.advertiser', 'Advertiser'),
                path: `${basePath}/dashboard`,
                icon: FleetIcons.Dashboard,
              },
              { label: t('nav.campaigns', 'Campaigns') },
            ]}
            className="mb-2"
          />
          <h1 className="text-2xl font-black text-slate-900 dark:text-zinc-100 tracking-tight">{t('campaigns_list.title', 'Campaigns')}</h1>
          <p className="text-sm text-slate-500 dark:text-zinc-400 mt-0.5">{t('campaigns_list.subtitle', 'Manage, track, and monitor all your transit advertising campaigns.')}</p>
        </div>
        <div className="flex items-center gap-2.5 w-full sm:w-auto">
          <RefreshButton onClick={handleRefresh} loading={refreshing} />

          {(canCreateCampaign || isSuperAdmin) && (
            <Link
              to={`${basePath}/campaigns/create`}
              className="w-full sm:w-auto inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-xs sm:text-sm font-bold active:scale-[0.99] transition-all shadow-sm shrink-0 cursor-pointer"
            >
              <FleetIcons.Plus className="w-4 h-4 text-white" />
              <span>{t('campaigns_list.create_btn', 'Create Campaign')}</span>
            </Link>
          )}
        </div>
      </div>

      {/* Controls Bar: Search + Sort + View Switch */}
      <div className="flex flex-col md:flex-row items-stretch md:items-center justify-between gap-3">
        
        {/* Search Bar */}
        <div className="relative flex-1">
          <FleetIcons.Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-4 h-4 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={handleSearchChange}
            placeholder={t('campaigns_list.search_placeholder', 'Search by campaign name, brand, or ID...')}
            className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 text-sm text-slate-900 dark:text-white placeholder-slate-400 dark:placeholder-zinc-500 focus:outline-none focus:ring-2 focus:ring-slate-300 dark:focus:ring-zinc-700 transition-all shadow-sm font-medium"
          />
          {search && (
            <button
              onClick={() => { setSearch(''); setCurrentPage(1); }}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-xs font-bold text-slate-400 dark:text-zinc-400 hover:text-slate-600 dark:hover:text-zinc-200 bg-slate-100 dark:bg-zinc-800 hover:bg-slate-200 dark:hover:bg-zinc-700 px-1.5 py-0.5 rounded-md cursor-pointer transition-colors"
            >
              <FleetIcons.Close className="w-3.5 h-3.5" />
            </button>
          )}
        </div>

        {/* Filters and View Mode Switch */}
        <div className="flex items-center gap-2.5 overflow-x-auto no-scrollbar pb-1 md:pb-0">
          
          {/* Sort Selector */}
          <select
            value={sortBy}
            onChange={e => setSortBy(e.target.value)}
            className="px-3.5 py-2.5 rounded-xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 text-xs sm:text-sm text-slate-700 dark:text-zinc-300 font-semibold focus:outline-none focus:ring-2 focus:ring-slate-300 dark:focus:ring-zinc-700 shadow-sm cursor-pointer"
          >
            <option value="Recent">{t('campaigns_list.sort_recent', 'Sort: Recent First')}</option>
            <option value="Name">{t('campaigns_list.sort_name', 'Sort: Name (A-Z)')}</option>
            <option value="Budget-High">{t('campaigns_list.sort_budget_high', 'Sort: Budget (High to Low)')}</option>
            <option value="Budget-Low">{t('campaigns_list.sort_budget_low', 'Sort: Budget (Low to High)')}</option>
            <option value="Screens">{t('campaigns_list.sort_screens', 'Sort: Most Screens')}</option>
          </select>

          {/* View Mode Toggle */}
          <ViewModeToggle
            viewMode={viewMode}
            onViewModeChange={setViewMode}
            tableValue="table"
            cardValue="card"
          />
        </div>
      </div>

      {/* Filter Tabs */}
      <div className="flex items-center gap-1.5 bg-slate-100 dark:bg-zinc-900/90 p-1.5 rounded-2xl w-full sm:w-fit overflow-x-auto no-scrollbar border border-slate-200/60 dark:border-zinc-800">
        {tabs.map(tab => (
          <button
            key={tab}
            onClick={() => handleTabChange(tab)}
            className={`whitespace-nowrap px-4 py-2 rounded-xl text-xs font-bold transition-all shrink-0 cursor-pointer ${
              activeTab === tab
                ? 'bg-white dark:bg-zinc-800 text-slate-900 dark:text-white shadow-sm border border-slate-200/60 dark:border-zinc-700'
                : 'text-slate-500 dark:text-zinc-400 hover:text-slate-800 dark:hover:text-zinc-200'
            }`}
          >
            {translateCampaignLabel(t, tab)}
            <span className={`ml-1.5 text-[10px] font-bold px-1.5 py-0.5 rounded-full transition-colors ${
              activeTab === tab
                ? 'bg-slate-100 dark:bg-zinc-700 text-slate-900 dark:text-zinc-200'
                : 'bg-slate-200/70 dark:bg-zinc-800 text-slate-600 dark:text-zinc-400'
            }`}>
              {tabCounts[tab]}
            </span>
          </button>
        ))}
      </div>

      {/* VIEW 1: CARD GRID VIEW (Clean modern card design, unclipped popup) */}
      {viewMode === 'card' && paginatedCampaigns.length > 0 && (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
          {paginatedCampaigns.map((campaign) => (
            <div
              key={campaign.id}
              className="bg-white dark:bg-zinc-900 border border-slate-200/90 dark:border-zinc-800 rounded-2xl shadow-xs hover:shadow-md hover:border-indigo-300 dark:hover:border-zinc-700 transition-all flex flex-col group relative"
            >
              {/* Top Accent Gradient Line */}
              <div className="h-1.5 w-full bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-t-2xl" />

              {/* Card Header & Content */}
              <div className="p-5 flex-1 flex flex-col justify-between space-y-4">

                <div className="space-y-3">
                  {/* Top Meta Row: ID + Status + 3-Dots */}
                  <div className="flex items-center justify-between gap-2">
                    <span className="px-2.5 py-1 rounded-lg bg-slate-100 dark:bg-zinc-800 text-slate-800 dark:text-zinc-200 text-[11px] font-mono font-bold border border-slate-200 dark:border-zinc-700">
                      {campaign.id}
                    </span>

                    <div className="flex items-center gap-2">
                      <span className={`px-2.5 py-1 rounded-full text-[10px] font-bold uppercase tracking-wider shadow-2xs ${statusColors[campaign.status] || 'bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-400'}`}>
                        {translateCampaignLabel(t, campaign.status)}
                      </span>

                      {/* 3-DOTS CONTEXT MENU BUTTON */}
                      <div className="relative">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            setOpenMenuId(openMenuId === campaign.id ? null : campaign.id);
                          }}
                          className="p-1.5 rounded-xl bg-slate-100 dark:bg-zinc-800 hover:bg-slate-200 dark:hover:bg-zinc-700 text-slate-600 dark:text-zinc-300 transition-colors border border-slate-200 dark:border-zinc-700 shadow-2xs cursor-pointer"
                          title={t('advertiser.campaigns.actions_title')}
                        >
                          <svg className="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                            <path d="M12 8c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0 2c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm0 6c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2z" />
                          </svg>
                        </button>

                        {/* 3-DOTS DROPDOWN MENU POPOVER */}
                        {openMenuId === campaign.id && (
                          <div
                            className="absolute right-0 top-9 z-50 w-48 bg-white dark:bg-zinc-800 border border-slate-200 dark:border-zinc-700 rounded-2xl shadow-2xl py-1.5 text-left text-xs font-semibold text-slate-700 dark:text-zinc-300 animate-in fade-in zoom-in-95"
                            onClick={(e) => e.stopPropagation()}
                          >
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuId(null);
                                navigate(`${basePath}/campaigns/${campaign.id}`);
                              }}
                              className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-slate-50 dark:hover:bg-zinc-700/60 text-slate-900 dark:text-white font-bold cursor-pointer"
                            >
                              <IconEye className="w-4 h-4 text-slate-600 dark:text-zinc-400" />
                              <span>{t('campaigns_list.view_details', 'View Details')}</span>
                            </button>

                            {/* Edit Campaign - Only if editable status & user has edit permission */}
                            {(canEditCampaign || isSuperAdmin) && ['draft', 'pending_approval', 'rejected'].includes(campaign.rawStatus || campaign.status?.toLowerCase()) && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  navigate(`${basePath}/campaigns/create?edit=${campaign.dbId || campaign.id}`);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-slate-50 dark:hover:bg-zinc-700/60 text-slate-700 dark:text-zinc-300 font-medium cursor-pointer"
                              >
                                <IconEdit className="w-4 h-4 text-slate-600 dark:text-zinc-400" />
                                <span>{t('campaigns_list.edit_campaign', 'Edit Campaign')}</span>
                              </button>
                            )}

                            {/* Verify Campaign - STRICT: Only if user has verify permission AND campaign is in pending approval */}
                            {(canVerifyCampaign || isSuperAdmin) && (campaign.rawStatus === 'pending_approval' || campaign.status === 'Under Review' || campaign.status === 'Pending Approval') && (
                              <button
                                type="button"
                                disabled={verifyingId === (campaign.dbId || campaign.id)}
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleVerify(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-emerald-50 dark:hover:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 font-bold disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer"
                              >
                                {verifyingId === (campaign.dbId || campaign.id) ? (
                                  <>
                                    <span className="w-3.5 h-3.5 border-2 border-emerald-600/30 border-t-emerald-600 rounded-full animate-spin shrink-0" />
                                    <span>{t('campaigns_list.verifying', 'Verifying...')}</span>
                                  </>
                                ) : (
                                  <>
                                    <IconCheckCircle className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                                    <span>{t('campaigns_list.verify_campaign', 'Verify Campaign')}</span>
                                  </>
                                )}
                              </button>
                            )}


                            {/* Start Broadcast - When Paid & Approved */}
                            {campaign.paymentStatus === 'Paid' && (campaign.status === 'Approved' || campaign.rawStatus === 'approved') && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleStart(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-emerald-50 dark:hover:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 font-bold cursor-pointer"
                              >
                                <IconPlay className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                                <span>{t('campaigns_list.start_broadcast', 'Start Broadcast')}</span>
                              </button>
                            )}

                            {/* Pause Ad */}
                            {campaign.status === 'Running' && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handlePause(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-amber-50 dark:hover:bg-amber-950/40 text-amber-700 dark:text-amber-400 font-bold cursor-pointer"
                              >
                                <IconPause className="w-4 h-4 text-amber-600 dark:text-amber-400" />
                                <span>{t('campaigns_list.pause_ad', 'Pause Ad')}</span>
                              </button>
                            )}

                            {/* Resume Ad */}
                            {campaign.status === 'Paused' && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleStart(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-emerald-50 dark:hover:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 font-bold cursor-pointer"
                              >
                                <IconPlay className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                                <span>{t('campaigns_list.resume_ad', 'Resume Ad')}</span>
                              </button>
                            )}

                            {/* End Campaign */}
                            {(campaign.status === 'Running' || campaign.status === 'Paused') && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleEnd(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-rose-50 dark:hover:bg-rose-950/40 text-rose-700 dark:text-rose-400 font-bold cursor-pointer"
                              >
                                <IconStop className="w-4 h-4 text-rose-600 dark:text-rose-400" />
                                <span>{t('campaigns_list.end_campaign', 'End Campaign')}</span>
                              </button>
                            )}

                            <div className="my-1 border-t border-slate-100 dark:border-zinc-700" />

                            {/* View Analytics */}
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuId(null);
                                navigate(`${basePath}/campaigns/${campaign.id}/analytics`);
                              }}
                              className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-slate-50 dark:hover:bg-zinc-700/60 text-slate-700 dark:text-zinc-300 font-medium cursor-pointer"
                            >
                              <IconBarChart className="w-4 h-4 text-slate-600 dark:text-zinc-400" />
                              <span>{t('campaigns_list.view_analytics', 'View Analytics')}</span>
                            </button>

                            {/* Delete Campaign - Only if draft/pending/rejected & user has delete permission */}
                            {(canDeleteCampaign || isSuperAdmin) && ['draft', 'pending_approval', 'rejected'].includes(campaign.rawStatus || campaign.status?.toLowerCase()) && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleDelete(campaign);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-rose-50 dark:hover:bg-rose-950/40 text-rose-700 dark:text-rose-400 font-bold cursor-pointer"
                              >
                                <IconTrash className="w-4 h-4 text-rose-600 dark:text-rose-400" />
                                <span>{t('campaigns_list.delete_campaign', 'Delete Campaign')}</span>
                              </button>
                            )}
                          </div>
                        )}
                      </div>
                    </div>
                  </div>

                  {/* Campaign Title & Customer Info */}
                  <div>
                    <h3 className="text-base font-black text-slate-900 dark:text-white tracking-tight leading-snug line-clamp-1" title={campaign.name}>
                      {campaign.name}
                    </h3>
                    <div className="flex flex-wrap items-center gap-1.5 mt-1 text-xs text-slate-500 dark:text-zinc-400 font-medium">
                      <span className="font-bold text-slate-700 dark:text-zinc-300">{campaign.brandName}</span>
                      {campaign.clientName && (
                        <>
                          <span className="text-slate-300 dark:text-zinc-600">·</span>
                          <span className="inline-flex items-center gap-1.5 px-2 py-0.5 rounded-md bg-blue-50 dark:bg-blue-950/40 text-blue-800 dark:text-blue-300 font-semibold border border-blue-100 dark:border-blue-900/60 text-[11px]">
                            <IconUser className="w-3 h-3 text-blue-600 dark:text-blue-400" />
                            <span>{t('campaigns_list.client_prefix', 'Client:')}</span>
                            <span className="font-bold">{campaign.clientName}</span>
                          </span>
                        </>
                      )}
                    </div>
                  </div>

                  {/* Badges Row: Format, QR, Payment */}
                  <div className="flex flex-wrap items-center gap-1.5 pt-0.5">
                    {campaign.mediaType && (
                      <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-md bg-slate-100 dark:bg-zinc-800 text-slate-700 dark:text-zinc-300 text-[10px] font-bold uppercase tracking-wider border border-slate-200 dark:border-zinc-700">
                        {campaign.mediaType === 'video' ? (
                          <>
                            <IconVideo className="w-3 h-3 text-indigo-600 dark:text-indigo-400" />
                            <span>{t('advertiser.campaigns.media_video')}</span>
                          </>
                        ) : campaign.mediaType === 'pdf' ? (
                          <>
                            <IconDocument className="w-3 h-3 text-rose-600 dark:text-rose-400" />
                            <span>{t('advertiser.campaigns.media_pdf')}</span>
                          </>
                        ) : campaign.mediaType === 'url' ? (
                          <>
                            <IconLink className="w-3 h-3 text-blue-600 dark:text-blue-400" />
                            <span>{t('ag.advertiser.campaignslistpage.url', 'URL')}</span>
                          </>
                        ) : (
                          <>
                            <IconImage className="w-3 h-3 text-emerald-600 dark:text-emerald-400" />
                            <span>{t('advertiser.campaigns.media_image')}</span>
                          </>
                        )}
                      </span>
                    )}
                    {campaign.qrCode && (
                      <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-md bg-emerald-50 dark:bg-emerald-950/40 text-emerald-800 dark:text-emerald-300 text-[10px] font-bold border border-emerald-200/80 dark:border-emerald-900/60 font-mono">
                        <IconQrCode className="w-3 h-3 text-emerald-600 dark:text-emerald-400" />
                        <span>{campaign.qrCode}</span>
                      </span>
                    )}
                    <span className="px-2 py-0.5 rounded-md bg-indigo-50 dark:bg-indigo-950/40 text-indigo-700 dark:text-indigo-300 text-[10px] font-bold border border-indigo-100 dark:border-indigo-900/60">
                      {t('campaigns_list.payment_prefix', 'Payment:')} {translateCampaignLabel(t, campaign.paymentStatus)}
                    </span>
                    {(campaign.paymentMode === 'offline' || campaign.raw?.payment?.payment_mode === 'offline') && (
                      <span className="px-2 py-0.5 rounded-md bg-amber-50 dark:bg-amber-950/40 text-amber-700 dark:text-amber-300 text-[10px] font-bold border border-amber-200 dark:border-amber-800">
                        {t('ag.advertiser.campaignslistpage.offline', 'OFFLINE')}
                      </span>
                    )}
                    {(campaign.paymentMode === 'online' || campaign.raw?.payment?.payment_mode === 'online') && campaign.paymentStatus === 'Paid' && (
                      <span className="px-2 py-0.5 rounded-md bg-emerald-50 dark:bg-emerald-950/40 text-emerald-700 dark:text-emerald-300 text-[10px] font-bold border border-emerald-200 dark:border-emerald-800">
                        {t('ag.advertiser.campaignslistpage.online_paid', 'ONLINE PAID')}
                      </span>
                    )}
                  </div>
                </div>

                {/* Schedule & Budget Bar */}
                <div className="flex items-center justify-between text-xs pt-3 pb-2 border-t border-slate-100 dark:border-zinc-800">
                  <div>
                    <p className="text-[11px] text-slate-400 dark:text-zinc-500 font-medium">{t('campaigns_list.flight_duration', 'Flight Duration')}</p>
                    <p className="font-bold text-slate-700 dark:text-zinc-300 mt-0.5">{campaign.startDate} – {campaign.endDate}</p>
                  </div>
                  <div className="text-right">
                    <p className="text-[11px] text-slate-400 dark:text-zinc-500 font-medium">{t('campaigns_list.total_amount', 'Total Amount')}</p>
                    <p className="font-black text-slate-900 dark:text-white text-sm mt-0.5">
                      ₹ {campaign.totalAmount > 0 ? campaign.totalAmount.toLocaleString('en-IN') : '0'}
                    </p>
                  </div>
                </div>

                {/* Target Screens Pill */}
                <div className="bg-slate-50 dark:bg-zinc-800/60 p-2.5 rounded-xl border border-slate-100 dark:border-zinc-800 text-center text-xs">
                  <p className="text-[10px] text-slate-500 dark:text-zinc-400 font-bold uppercase tracking-wider">{campaign.raw?.delivery_mode === 'geofence' ? t('geofence.title', 'Location & Geofencing') : t('campaigns_list.target_screens', 'Target Screens')}</p>
                  <p className="font-black text-blue-700 dark:text-blue-400 text-sm mt-0.5 flex items-center justify-center gap-1.5">
                    <IconScreen className="w-3.5 h-3.5 text-blue-600 dark:text-blue-400" />
                    <span>{campaign.raw?.delivery_mode === 'geofence' ? <CampaignGeofenceSummary compact campaign={campaign.raw} /> : campaign.totalScreens.toLocaleString()}</span>
                  </p>
                </div>


                {/* Bottom Action Footer */}
                <div className="pt-2 flex items-center justify-between gap-2 border-t border-slate-100 dark:border-zinc-800">
                  <div className="flex items-center gap-1.5">
                    <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
                    <span className="text-[11px] text-slate-600 dark:text-zinc-400 font-medium">
                      {campaign.cities} {campaign.cities === 1 ? t("ag.superadmin.assignedworkorderspage.city", "City") : t("ag.advertiser.campaignslistpage.cities", "Cities")}
                      {campaign.fleetOperators?.[0] ? ` · ${campaign.fleetOperators[0]}` : ''}
                    </span>
                  </div>

                  <Link
                    to={`${basePath}/campaigns/${campaign.id}`}
                    className="inline-flex items-center gap-1 text-xs font-extrabold text-blue-600 dark:text-blue-400 hover:text-blue-800 dark:hover:text-blue-300 transition-colors group-hover:translate-x-0.5 duration-200"
                  >
                    <span>{t('campaigns_list.view_details', 'View Details')}</span>
                    <FleetIcons.ArrowRight className="w-3 h-3 inline" />
                  </Link>
                </div>

              </div>
            </div>
          ))}
        </div>
      )}

      {/* VIEW 2: TABLE / LIST VIEW (UNCLIPPED POPUP DROPDOWN) */}
      {viewMode === 'table' && paginatedCampaigns.length > 0 && (
        <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl shadow-sm overflow-visible relative min-h-[320px]">
          <div className="overflow-x-auto pb-28 pt-1 no-scrollbar overflow-y-visible">
            <table className="w-full min-w-[640px] text-left border-collapse">
              <thead>
                <tr className="border-b border-slate-200 dark:border-zinc-800 bg-slate-50/80 dark:bg-zinc-950/60 text-[11px] font-black uppercase text-slate-500 dark:text-zinc-400 tracking-wider">
                  <th className="py-3.5 px-4 sm:px-6">{t('campaigns_list.table_campaign', 'Campaign')}</th>
                  <th className="py-3.5 px-4">{t('campaigns_list.table_status', 'Status')}</th>
                  <th className="py-3.5 px-4 hidden md:table-cell">{t('campaigns_list.table_duration', 'Duration')}</th>
                  <th className="py-3.5 px-4 hidden lg:table-cell">{t('campaigns_list.table_target_screens', 'Target Screens')}</th>
                  <th className="py-3.5 px-4">{t('campaigns_list.table_total_amount', 'Total Amount')}</th>
                  <th className="py-3.5 px-4 hidden sm:table-cell">{t('campaigns_list.table_impressions', 'Impressions')}</th>
                  <th className="py-3.5 px-4 sm:px-6 text-right">{t('campaigns_list.table_actions', 'Actions')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 dark:divide-zinc-800 text-xs">
                {paginatedCampaigns.map((campaign) => (
                  <tr key={campaign.id} className="hover:bg-slate-50/80 dark:hover:bg-zinc-800/50 transition-colors group">
                    
                    {/* Campaign Info + Icon Box */}
                    <td className="py-4 px-4 sm:px-6">
                      <div className="flex items-center gap-3">
                        <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-blue-50 to-indigo-100 dark:from-zinc-800 dark:to-zinc-800/80 border border-blue-200/80 dark:border-zinc-700 text-blue-700 dark:text-blue-400 flex items-center justify-center font-bold text-sm shrink-0">
                          {campaign.mediaType === 'video' ? (
                            <IconVideo className="w-5 h-5 text-indigo-600 dark:text-indigo-400" />
                          ) : campaign.mediaType === 'pdf' ? (
                            <IconDocument className="w-5 h-5 text-rose-600 dark:text-rose-400" />
                          ) : campaign.mediaType === 'url' ? (
                            <IconLink className="w-5 h-5 text-blue-600 dark:text-blue-400" />
                          ) : (
                            <IconMegaphone className="w-5 h-5 text-blue-600 dark:text-blue-400" />
                          )}
                        </div>
                        <div className="min-w-0">
                          <Link
                            to={`${basePath}/campaigns/${campaign.id}`}
                            className="font-bold text-slate-900 dark:text-white group-hover:text-blue-600 dark:group-hover:text-blue-400 truncate block text-sm transition-colors"
                          >
                            {campaign.name}
                          </Link>
                          <p className="text-[11px] text-slate-400 dark:text-zinc-500 font-medium truncate mt-0.5">
                            {campaign.brandName} {campaign.clientName ? `· Client: ${campaign.clientName}` : ''} · <span className="font-mono text-slate-500 dark:text-zinc-400">{campaign.id}</span>
                          </p>
                        </div>
                      </div>
                    </td>

                    {/* Status & Payment Mode Badge */}
                    <td className="py-4 px-4 whitespace-nowrap">
                      <div className="flex items-center gap-1.5 flex-wrap">
                        <span className={`px-2.5 py-1 rounded-full text-[10px] font-bold uppercase tracking-wider inline-block ${statusColors[campaign.status] || 'bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-400'}`}>
                          {translateCampaignLabel(t, campaign.status)}
                        </span>
                        {(campaign.paymentMode === 'offline' || campaign.raw?.payment?.payment_mode === 'offline') && (
                          <span className="px-2 py-0.5 rounded-md bg-amber-50 dark:bg-amber-950/40 text-amber-700 dark:text-amber-300 text-[9px] font-bold border border-amber-200 dark:border-amber-800">
                            {t('ag.advertiser.campaignslistpage.offline', 'OFFLINE')}
                          </span>
                        )}
                        {(campaign.paymentMode === 'online' || campaign.raw?.payment?.payment_mode === 'online') && campaign.paymentStatus === 'Paid' && (
                          <span className="px-2 py-0.5 rounded-md bg-emerald-50 dark:bg-emerald-950/40 text-emerald-700 dark:text-emerald-300 text-[9px] font-bold border border-emerald-200 dark:border-emerald-800">
                            {t('ag.advertiser.campaignslistpage.online_paid', 'ONLINE PAID')}
                          </span>
                        )}
                      </div>
                    </td>

                    {/* Duration */}
                    <td className="py-4 px-4 whitespace-nowrap text-slate-600 dark:text-zinc-300 font-medium hidden md:table-cell">
                      {campaign.startDate} – {campaign.endDate}
                    </td>

                    {/* Target Screens */}
                    <td className="py-4 px-4 whitespace-nowrap hidden lg:table-cell">
                      <p className="font-bold text-slate-900 dark:text-white">{campaign.raw?.delivery_mode === 'geofence' ? <CampaignGeofenceSummary compact campaign={campaign.raw} /> : campaign.totalScreens.toLocaleString()} {campaign.raw?.delivery_mode !== 'geofence' && t('ag.advertiser.campaignslistpage.screens', 'Screens')}</p>
                      <p className="text-[10px] text-slate-400 dark:text-zinc-500">{campaign.cities} {t('ag.advertiser.campaignslistpage.cities', 'Cities')}</p>
                    </td>

                    {/* Total Amount */}
                    <td className="py-4 px-4 whitespace-nowrap font-black text-slate-900 dark:text-white">
                      ₹ {campaign.totalAmount > 0 ? campaign.totalAmount.toLocaleString('en-IN') : '0'}
                    </td>

                    {/* Impressions */}
                    <td className="py-4 px-4 whitespace-nowrap text-slate-600 dark:text-zinc-300 font-bold hidden sm:table-cell">
                      {campaign.impressions > 0 ? (campaign.impressions / 1000000).toFixed(1) + 'M' : '–'}
                    </td>

                    {/* Actions — EXCLUSIVELY 3-DOTS BUTTON WITH HIGHEST Z-INDEX */}
                    <td className="py-4 px-4 sm:px-6 text-right whitespace-nowrap relative">
                      <div className="flex items-center justify-end relative">
                        <button
                          type="button"
                          onClick={(e) => {
                            e.stopPropagation();
                            setOpenMenuId(openMenuId === campaign.id ? null : campaign.id);
                          }}
                          className="p-2 rounded-xl border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-800 hover:bg-slate-100 dark:hover:bg-zinc-700 text-slate-700 dark:text-zinc-300 transition-colors shadow-sm cursor-pointer"
                          title={t('advertiser.campaigns.actions_title')}
                        >
                          <svg className="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                            <path d="M12 8c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0 2c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm0 6c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2z" />
                          </svg>
                        </button>

                        {/* UNCLIPPED POPUP DROPDOWN MENU */}
                        {openMenuId === campaign.id && (
                          <div
                            className="absolute right-0 top-full mt-1 z-50 w-48 bg-white dark:bg-zinc-800 border border-slate-200 dark:border-zinc-700 rounded-2xl shadow-2xl py-1.5 text-left text-xs font-semibold text-slate-700 dark:text-zinc-200 animate-in fade-in zoom-in-95"
                            onClick={(e) => e.stopPropagation()}
                          >
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuId(null);
                                navigate(`${basePath}/campaigns/${campaign.id}`);
                              }}
                              className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-slate-50 dark:hover:bg-zinc-700/60 text-slate-900 dark:text-white font-bold cursor-pointer"
                            >
                              <IconEye className="w-4 h-4 text-slate-600 dark:text-zinc-400" />
                              <span>{t('campaigns_list.view_details', 'View Details')}</span>
                            </button>

                            {/* Edit Campaign - Only if editable status & user has edit permission */}
                            {(canEditCampaign || isSuperAdmin) && ['draft', 'pending_approval', 'rejected'].includes(campaign.rawStatus || campaign.status?.toLowerCase()) && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  navigate(`${basePath}/campaigns/create?edit=${campaign.dbId || campaign.id}`);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-slate-50 dark:hover:bg-zinc-700/60 text-slate-700 dark:text-zinc-300 font-medium cursor-pointer"
                              >
                                <IconEdit className="w-4 h-4 text-slate-600 dark:text-zinc-400" />
                                <span>{t('campaigns_list.edit_campaign', 'Edit Campaign')}</span>
                              </button>
                            )}

                            {/* Verify Campaign - STRICT: Only if user has verify permission AND campaign is in pending approval */}
                            {(canVerifyCampaign || isSuperAdmin) && (campaign.rawStatus === 'pending_approval' || campaign.status === 'Under Review' || campaign.status === 'Pending Approval') && (
                              <button
                                type="button"
                                disabled={verifyingId === (campaign.dbId || campaign.id)}
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleVerify(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-emerald-50 dark:hover:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 font-bold disabled:opacity-50 disabled:cursor-not-allowed cursor-pointer"
                              >
                                {verifyingId === (campaign.dbId || campaign.id) ? (
                                  <>
                                    <span className="w-3.5 h-3.5 border-2 border-emerald-600/30 border-t-emerald-600 rounded-full animate-spin shrink-0" />
                                    <span>{t('campaigns_list.verifying', 'Verifying...')}</span>
                                  </>
                                ) : (
                                  <>
                                    <IconCheckCircle className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                                    <span>{t('campaigns_list.verify_campaign', 'Verify Campaign')}</span>
                                  </>
                                )}
                              </button>
                            )}

                            {/* Start Broadcast - When Paid & Approved */}
                            {campaign.paymentStatus === 'Paid' && (campaign.status === 'Approved' || campaign.rawStatus === 'approved') && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleStart(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-emerald-50 dark:hover:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 font-bold cursor-pointer"
                              >
                                <IconPlay className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                                <span>{t('campaigns_list.start_broadcast', 'Start Broadcast')}</span>
                              </button>
                            )}

                            {/* Pause Ad */}
                            {campaign.status === 'Running' && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handlePause(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-amber-50 dark:hover:bg-amber-950/40 text-amber-700 dark:text-amber-400 font-bold cursor-pointer"
                              >
                                <IconPause className="w-4 h-4 text-amber-600 dark:text-amber-400" />
                                <span>{t('campaigns_list.pause_ad', 'Pause Ad')}</span>
                              </button>
                            )}

                            {/* Resume Ad */}
                            {campaign.status === 'Paused' && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleStart(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-emerald-50 dark:hover:bg-emerald-950/40 text-emerald-700 dark:text-emerald-400 font-bold cursor-pointer"
                              >
                                <IconPlay className="w-4 h-4 text-emerald-600 dark:text-emerald-400" />
                                <span>{t('campaigns_list.resume_ad', 'Resume Ad')}</span>
                              </button>
                            )}

                            {/* End Campaign */}
                            {(campaign.status === 'Running' || campaign.status === 'Paused') && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleEnd(campaign.dbId || campaign.id);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-rose-50 dark:hover:bg-rose-950/40 text-rose-700 dark:text-rose-400 font-bold cursor-pointer"
                              >
                                <IconStop className="w-4 h-4 text-rose-600 dark:text-rose-400" />
                                <span>{t('campaigns_list.end_campaign', 'End Campaign')}</span>
                              </button>
                            )}

                            <div className="my-1 border-t border-slate-100 dark:border-zinc-700/60" />

                            {/* View Analytics */}
                            <button
                              type="button"
                              onClick={() => {
                                setOpenMenuId(null);
                                navigate(`${basePath}/campaigns/${campaign.id}/analytics`);
                              }}
                              className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-slate-50 dark:hover:bg-zinc-700/60 text-slate-700 dark:text-zinc-300 font-medium cursor-pointer"
                            >
                              <IconBarChart className="w-4 h-4 text-slate-600 dark:text-zinc-400" />
                              <span>{t('campaigns_list.view_analytics', 'View Analytics')}</span>
                            </button>

                            {/* Delete Campaign - Only if draft/pending/rejected & user has delete permission */}
                            {(canDeleteCampaign || isSuperAdmin) && ['draft', 'pending_approval', 'rejected'].includes(campaign.rawStatus || campaign.status?.toLowerCase()) && (
                              <button
                                type="button"
                                onClick={() => {
                                  setOpenMenuId(null);
                                  handleDelete(campaign);
                                }}
                                className="w-full px-3.5 py-2 flex items-center gap-2.5 hover:bg-rose-50 dark:hover:bg-rose-950/40 text-rose-700 dark:text-rose-400 font-bold cursor-pointer"
                              >
                                <IconTrash className="w-4 h-4 text-rose-600 dark:text-rose-400" />
                                <span>{t('campaigns_list.delete_campaign', 'Delete Campaign')}</span>
                              </button>
                            )}
                          </div>
                        )}
                      </div>
                    </td>

                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* Global Standard Pagination Component */}
      {totalItems > 0 && (
        <Pagination
          currentPage={currentPage}
          totalPages={totalPages}
          totalItems={totalItems}
          pageSize={itemsPerPage}
          pageSizeOptions={[6, 10, 20, 50]}
          onPageChange={(page) => {
            setCurrentPage(page);
            window.scrollTo({ top: 0, behavior: 'smooth' });
          }}
          onPageSizeChange={(size) => {
            setItemsPerPage(size);
            setCurrentPage(1);
          }}
        />
      )}

      {/* Empty State */}
      {paginatedCampaigns.length === 0 && (
        <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-12 text-center space-y-4">
          <div className="w-16 h-16 bg-slate-100 dark:bg-zinc-800 rounded-2xl flex items-center justify-center mx-auto text-slate-400 dark:text-zinc-500">
            <FleetIcons.Campaigns className="w-8 h-8 text-slate-400 dark:text-zinc-500" />
          </div>
          <div>
            <h3 className="text-base font-bold text-slate-900 dark:text-white">{t('campaigns_list.no_campaigns_found', 'No campaigns found')}</h3>
            <p className="text-xs text-slate-500 dark:text-zinc-400 max-w-sm mx-auto mt-1">
              {t('campaigns_list.no_campaigns_sub', 'Try clearing your search terms or filter criteria to see available transit campaigns.')}
            </p>
          </div>
          <div className="flex items-center justify-center gap-2 pt-2">
            <button
              onClick={() => { setSearch(''); handleTabChange('All'); }}
              className="px-4 py-2 rounded-xl bg-slate-900 dark:bg-zinc-800 hover:bg-slate-800 dark:hover:bg-zinc-700 text-white text-xs font-bold transition-colors shadow-xs border dark:border-zinc-700 cursor-pointer"
            >
              {t('ag.advertiser.campaignslistpage.clear_filters', 'Clear Filters')}
            </button>
            <RefreshButton onClick={handleRefresh} loading={refreshing} label={t('campaigns_list.refresh_list', 'Refresh List')} />
          </div>
        </div>
      )}

    </div>
  );
};
