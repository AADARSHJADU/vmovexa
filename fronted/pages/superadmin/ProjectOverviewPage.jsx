import { useMemo, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import toast from 'react-hot-toast';
import { useTranslation } from '../../hooks/useTranslation';
import { FleetIcons } from '../../components/FleetIcons';
import { Breadcrumb } from '../../components/ui/Breadcrumb';
import {
  PORTAL_ORDER,
  getApprovalMatrix,
  getProjectOverviewPortals,
} from '../../data/projectOverviewData';

const PORTAL_THEMES = {
  indigo: {
    tabActive: 'bg-indigo-600 text-white border-indigo-600',
    iconBg: 'bg-indigo-50 dark:bg-indigo-950/50 border-indigo-200/80 dark:border-indigo-900/60',
    iconText: 'text-indigo-600 dark:text-indigo-400',
    stepNum: 'bg-indigo-600 text-white',
    sectionBar: 'bg-indigo-50/50 dark:bg-indigo-950/20',
  },
  blue: {
    tabActive: 'bg-blue-600 text-white border-blue-600',
    iconBg: 'bg-blue-50 dark:bg-blue-950/50 border-blue-200/80 dark:border-blue-900/60',
    iconText: 'text-blue-600 dark:text-blue-400',
    stepNum: 'bg-blue-600 text-white',
    sectionBar: 'bg-blue-50/50 dark:bg-blue-950/20',
  },
  sky: {
    tabActive: 'bg-sky-600 text-white border-sky-600',
    iconBg: 'bg-sky-50 dark:bg-sky-950/50 border-sky-200/80 dark:border-sky-900/60',
    iconText: 'text-sky-600 dark:text-sky-400',
    stepNum: 'bg-sky-600 text-white',
    sectionBar: 'bg-sky-50/50 dark:bg-sky-950/20',
  },
  emerald: {
    tabActive: 'bg-emerald-600 text-white border-emerald-600',
    iconBg: 'bg-emerald-50 dark:bg-emerald-950/50 border-emerald-200/80 dark:border-emerald-900/60',
    iconText: 'text-emerald-600 dark:text-emerald-400',
    stepNum: 'bg-emerald-600 text-white',
    sectionBar: 'bg-emerald-50/50 dark:bg-emerald-950/20',
  },
  fuchsia: {
    tabActive: 'bg-fuchsia-600 text-white border-fuchsia-600',
    iconBg: 'bg-fuchsia-50 dark:bg-fuchsia-950/50 border-fuchsia-200/80 dark:border-fuchsia-900/60',
    iconText: 'text-fuchsia-600 dark:text-fuchsia-400',
    stepNum: 'bg-fuchsia-600 text-white',
    sectionBar: 'bg-fuchsia-50/50 dark:bg-fuchsia-950/20',
  },
  amber: {
    tabActive: 'bg-amber-600 text-white border-amber-600',
    iconBg: 'bg-amber-50 dark:bg-amber-950/50 border-amber-200/80 dark:border-amber-900/60',
    iconText: 'text-amber-600 dark:text-amber-400',
    stepNum: 'bg-amber-600 text-white',
    sectionBar: 'bg-amber-50/50 dark:bg-amber-950/20',
  },
  teal: {
    tabActive: 'bg-teal-600 text-white border-teal-600',
    iconBg: 'bg-teal-50 dark:bg-teal-950/50 border-teal-200/80 dark:border-teal-900/60',
    iconText: 'text-teal-600 dark:text-teal-400',
    stepNum: 'bg-teal-600 text-white',
    sectionBar: 'bg-teal-50/50 dark:bg-teal-950/20',
  },
  cyan: {
    tabActive: 'bg-cyan-600 text-white border-cyan-600',
    iconBg: 'bg-cyan-50 dark:bg-cyan-950/50 border-cyan-200/80 dark:border-cyan-900/60',
    iconText: 'text-cyan-600 dark:text-cyan-400',
    stepNum: 'bg-cyan-600 text-white',
    sectionBar: 'bg-cyan-50/50 dark:bg-cyan-950/20',
  },
};

const APPROVAL_BADGE_STYLES = {
  superadmin: 'bg-purple-50 dark:bg-purple-950/40 text-purple-700 dark:text-purple-300 border-purple-200/80 dark:border-purple-900/60',
  admin: 'bg-indigo-50 dark:bg-indigo-950/40 text-indigo-700 dark:text-indigo-300 border-indigo-200/80 dark:border-indigo-900/60',
  gateway: 'bg-amber-50 dark:bg-amber-950/40 text-amber-700 dark:text-amber-300 border-amber-200/80 dark:border-amber-900/60',
  finance: 'bg-teal-50 dark:bg-teal-950/40 text-teal-700 dark:text-teal-300 border-teal-200/80 dark:border-teal-900/60',
  self: 'bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-300 border-slate-200 dark:border-zinc-700',
};

const withSequentialNumbers = (sections) => {
  let num = 0;
  return sections.map((sec) => {
    const numberedSteps = [];
    for (const step of sec.steps) {
      num += 1;
      numberedSteps.push({ ...step, stepNum: String(num).padStart(2, '0') });
    }
    return { ...sec, steps: numberedSteps };
  });
};

const StepIcon = ({ name, className }) => {
  switch (name) {
    case 'Shield': return <FleetIcons.Shield className={className} />;
    case 'Security': return <FleetIcons.Security className={className} />;
    case 'Bus': return <FleetIcons.Bus className={className} />;
    case 'Driver': return <FleetIcons.Driver className={className} />;
    case 'Campaigns': return <FleetIcons.Campaigns className={className} />;
    case 'Bank': return <FleetIcons.Bank className={className} />;
    case 'Analytics': return <FleetIcons.Analytics className={className} />;
    case 'EdgeDevice': return <FleetIcons.EdgeDevice className={className} />;
    case 'Lock': return <FleetIcons.Lock className={className} />;
    case 'Dashboard': return <FleetIcons.Dashboard className={className} />;
    case 'Users': return <FleetIcons.Users className={className} />;
    case 'Billing': return <FleetIcons.Ticket className={className} />;
    case 'Settings': return <FleetIcons.Settings className={className} />;
    case 'Tracking': return <FleetIcons.Tracking className={className} />;
    case 'Reports': return <FleetIcons.Reports className={className} />;
    case 'Trips': return <FleetIcons.Trips className={className} />;
    case 'Bell': return <FleetIcons.Bell className={className} />;
    case 'Emergency': return <FleetIcons.Emergency className={className} />;
    case 'Gps': return <FleetIcons.Gps className={className} />;
    default: return <FleetIcons.Document className={className} />;
  }
};

export const ProjectOverviewPage = () => {
  const { t } = useTranslation();
  const navigate = useNavigate();

  const [activePortal, setActivePortal] = useState('admin');
  const [searchQuery, setSearchQuery] = useState('');
  const [showMatrix, setShowMatrix] = useState(false);

  const portals = useMemo(() => getProjectOverviewPortals(t), [t]);
  const approvalMatrix = useMemo(() => getApprovalMatrix(t), [t]);

  const currentPortal = portals[activePortal] || portals.admin;
  const theme = PORTAL_THEMES[currentPortal.accent] || PORTAL_THEMES.indigo;

  const totalStepsInPortal = useMemo(
    () => currentPortal.sections.reduce((acc, sec) => acc + sec.steps.length, 0),
    [currentPortal],
  );

  const filteredSections = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    const matched = !q
      ? currentPortal.sections
      : currentPortal.sections
          .map((sec) => {
            const sectionMatch = sec.sidebarLabel.toLowerCase().includes(q);
            const steps = sectionMatch
              ? sec.steps
              : sec.steps.filter((step) => (
                  step.title.toLowerCase().includes(q)
                  || step.sidebarItem.toLowerCase().includes(q)
                  || step.paragraph.toLowerCase().includes(q)
                  || step.approvalBadge.toLowerCase().includes(q)
                  || step.route.toLowerCase().includes(q)
                  || step.bullets.some((b) => b.toLowerCase().includes(q))
                ));
            return { ...sec, steps };
          })
          .filter((sec) => sec.steps.length > 0);

    return withSequentialNumbers(matched);
  }, [currentPortal.sections, searchQuery]);

  const matchedStepCount = useMemo(
    () => filteredSections.reduce((acc, sec) => acc + sec.steps.length, 0),
    [filteredSections],
  );

  const handleCopyRoute = async (route) => {
    try {
      await navigator.clipboard.writeText(route);
      toast.success(t('project_overview.route_copied', 'Copied route: {{route}}', { route }));
    } catch {
      toast.success(route);
    }
  };

  return (
    <div className="w-full space-y-3 animate-in fade-in duration-200">
      <Breadcrumb
        items={[
          { label: t('ag.superadmin.superuserpermissionspage.super_admin', 'Super Admin'), path: '/superadmin/dashboard' },
          { label: t('nav.project_overview', 'Project Overview') },
        ]}
        className="mb-1"
      />

      {/* Compact Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2.5 border-b border-slate-200 dark:border-zinc-800 pb-3">
        <div className="min-w-0">
          <div className="flex items-center gap-2 flex-wrap">
            <h1 className="text-sm sm:text-base font-bold text-slate-900 dark:text-white tracking-tight">
              {t('project_overview.title', 'VMOVEXA Project Flow & Portal Architecture')}
            </h1>
            <span className="text-[10px] font-bold px-2 py-0.5 rounded-full bg-slate-900 dark:bg-zinc-800 text-white border border-slate-800 dark:border-zinc-700">
              {PORTAL_ORDER.length} {t('project_overview.portals_badge', 'Portals')}
            </span>
          </div>
          <p className="text-[11px] sm:text-xs text-slate-500 dark:text-zinc-400 mt-0.5 leading-snug">
            {t('project_overview.subtitle', 'Sidebar-wise breakdown of actions, approval gates, and end-to-end execution across every portal.')}
          </p>
        </div>

        <div className="flex items-center gap-2 w-full sm:w-auto shrink-0">
          <button
            type="button"
            onClick={() => setShowMatrix((prev) => !prev)}
            aria-expanded={showMatrix}
            className={`flex-1 sm:flex-initial inline-flex items-center justify-center gap-1.5 px-2.5 py-1.5 rounded-lg border text-[11px] font-semibold transition-colors cursor-pointer ${
              showMatrix
                ? 'bg-blue-600 text-white border-blue-600'
                : 'bg-white dark:bg-zinc-900 text-slate-700 dark:text-zinc-200 border-slate-200 dark:border-zinc-800 hover:bg-slate-50 dark:hover:bg-zinc-800'
            }`}
          >
            <FleetIcons.ShieldCheck className={`w-3.5 h-3.5 ${showMatrix ? 'text-white' : 'text-emerald-600 dark:text-emerald-400'}`} />
            <span>{t('project_overview.approval_matrix_btn', 'Approval Matrix')}</span>
          </button>

          <Link
            to="/superadmin/roles"
            className="flex-1 sm:flex-initial inline-flex items-center justify-center gap-1.5 px-2.5 py-1.5 rounded-lg border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-900 hover:bg-slate-50 dark:hover:bg-zinc-800 text-slate-700 dark:text-zinc-200 text-[11px] font-semibold transition-colors"
          >
            <FleetIcons.Lock className="w-3.5 h-3.5 text-blue-600 dark:text-blue-400" />
            <span>{t('nav.roles', 'Roles & Permissions')}</span>
          </Link>
        </div>
      </div>

      {/* Collapsible Cross-Portal Approval Matrix */}
      {showMatrix && (
        <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-xl overflow-hidden shadow-2xs">
          <div className="px-3 py-2 border-b border-slate-200 dark:border-zinc-800 bg-slate-50 dark:bg-zinc-800/60 flex items-center justify-between gap-2">
            <div className="flex items-center gap-1.5 min-w-0">
              <FleetIcons.ShieldCheck className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400 shrink-0" />
              <h2 className="text-xs font-bold text-slate-900 dark:text-white truncate">
                {t('project_overview.matrix_title', 'Master Approval & Action Responsibility Matrix')}
              </h2>
            </div>
            <button
              type="button"
              onClick={() => setShowMatrix(false)}
              aria-label={t('common.close', 'Close')}
              className="text-slate-400 hover:text-slate-600 dark:hover:text-zinc-200 cursor-pointer"
            >
              <FleetIcons.Close className="w-3.5 h-3.5" />
            </button>
          </div>

          <div className="divide-y divide-slate-100 dark:divide-zinc-800">
            {approvalMatrix.map((row) => (
              <div key={row.id} className="p-2.5 sm:px-3 sm:py-2 grid grid-cols-1 md:grid-cols-12 gap-1.5 md:gap-2 items-start md:items-center text-[11px]">
                <div className="md:col-span-3 font-bold text-slate-900 dark:text-white">
                  {row.entity}
                </div>
                <div className="md:col-span-3 text-slate-600 dark:text-zinc-300">
                  <span className="font-semibold text-slate-500 dark:text-zinc-400 md:hidden">
                    {t('project_overview.matrix.col_initiator', 'Initiator')}:{' '}
                  </span>
                  {row.initiator}
                </div>
                <div className="md:col-span-2">
                  <span className="inline-flex items-center px-1.5 py-0.5 rounded bg-purple-50 dark:bg-purple-950/40 text-purple-700 dark:text-purple-300 border border-purple-200/80 dark:border-purple-900/60 text-[10px] font-bold">
                    {row.approver}
                  </span>
                </div>
                <div className="md:col-span-4 text-slate-600 dark:text-zinc-400 flex flex-wrap items-center gap-1.5 justify-between">
                  <span className="leading-snug">{row.rule}</span>
                  <code className="text-[10px] font-mono text-blue-600 dark:text-blue-400 bg-slate-100 dark:bg-zinc-800 px-1.5 py-0.5 rounded">
                    {row.where}
                  </code>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Portal Selector Bar + Filter */}
      <div className="bg-white dark:bg-zinc-900 p-2.5 rounded-xl border border-slate-200 dark:border-zinc-800 shadow-2xs space-y-2">
        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-2">
          <div
            role="tablist"
            aria-label={t('project_overview.tabs_label', 'Platform Portals')}
            className="flex items-center gap-1.5 overflow-x-auto pb-1 lg:pb-0 lg:flex-wrap no-scrollbar"
          >
            {PORTAL_ORDER.map((portalKey) => {
              const p = portals[portalKey];
              if (!p) return null;
              const isActive = activePortal === portalKey;
              const pTheme = PORTAL_THEMES[p.accent] || PORTAL_THEMES.indigo;
              const pStepCount = p.sections.reduce((acc, s) => acc + s.steps.length, 0);

              return (
                <button
                  key={portalKey}
                  type="button"
                  role="tab"
                  aria-selected={isActive}
                  onClick={() => {
                    setActivePortal(portalKey);
                    setSearchQuery('');
                  }}
                  className={`inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg text-[11px] font-semibold border transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                    isActive
                      ? pTheme.tabActive
                      : 'bg-slate-50 dark:bg-zinc-800/70 text-slate-700 dark:text-zinc-300 border-slate-200 dark:border-zinc-700/70 hover:bg-slate-100 dark:hover:bg-zinc-800'
                  }`}
                >
                  <StepIcon name={p.icon} className={`w-3.5 h-3.5 shrink-0 ${isActive ? 'text-white' : pTheme.iconText}`} />
                  <span>{p.shortLabel}</span>
                  <span
                    className={`text-[10px] px-1.5 py-0 rounded-full font-bold ${
                      isActive
                        ? 'bg-white/20 text-white'
                        : 'bg-slate-200/80 dark:bg-zinc-700 text-slate-700 dark:text-zinc-300'
                    }`}
                  >
                    {pStepCount}
                  </span>
                </button>
              );
            })}
          </div>

          <div className="relative w-full lg:w-60 shrink-0">
            <FleetIcons.Search className="w-3.5 h-3.5 text-slate-400 dark:text-zinc-500 absolute left-2.5 top-1/2 -translate-y-1/2 pointer-events-none" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder={t('project_overview.search_ph', 'Search sidebar, approval, route...')}
              className="w-full pl-8 pr-7 py-1.5 bg-slate-50 dark:bg-zinc-800/60 border border-slate-200 dark:border-zinc-700/70 rounded-lg text-[11px] text-slate-900 dark:text-zinc-100 placeholder:text-slate-400 dark:placeholder:text-zinc-500 focus:outline-none focus:ring-2 focus:ring-blue-500/20"
            />
            {searchQuery && (
              <button
                type="button"
                onClick={() => setSearchQuery('')}
                aria-label={t('common.clear', 'Clear')}
                className="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 dark:hover:text-zinc-200 cursor-pointer"
              >
                <FleetIcons.Close className="w-3 h-3" />
              </button>
            )}
          </div>
        </div>
      </div>

      {/* Selected Portal Overview Strip */}
      <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-xl p-3 shadow-2xs space-y-2">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2">
          <div className="flex items-start sm:items-center gap-2.5 min-w-0">
            <div className={`w-8 h-8 rounded-lg border flex items-center justify-center shrink-0 ${theme.iconBg}`}>
              <StepIcon name={currentPortal.icon} className={`w-4 h-4 ${theme.iconText}`} />
            </div>
            <div className="min-w-0">
              <div className="flex items-center gap-2 flex-wrap">
                <h2 className="text-xs sm:text-sm font-bold text-slate-900 dark:text-white">
                  {currentPortal.label}
                </h2>
                <code className="text-[10px] font-mono px-1.5 py-0.5 rounded bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-300 border border-slate-200 dark:border-zinc-700">
                  {currentPortal.roleCode}
                </code>
              </div>
              <p className="text-[11px] text-slate-600 dark:text-zinc-300 mt-0.5 leading-snug">
                {currentPortal.summary}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-1.5 shrink-0 self-start sm:self-center">
            <span className="text-[10px] font-semibold px-2 py-0.5 rounded-md bg-slate-100 dark:bg-zinc-800 text-slate-700 dark:text-zinc-300 border border-slate-200 dark:border-zinc-700">
              {currentPortal.sections.length} {t('project_overview.sidebar_groups', 'Sidebar Groups')}
            </span>
            <span className="text-[10px] font-semibold px-2 py-0.5 rounded-md bg-slate-100 dark:bg-zinc-800 text-slate-700 dark:text-zinc-300 border border-slate-200 dark:border-zinc-700">
              {matchedStepCount}/{totalStepsInPortal} {t('project_overview.steps_word', 'Steps')}
            </span>
          </div>
        </div>

        {/* Access Guard & Approval Note */}
        <div className="flex items-start gap-2 rounded-lg bg-slate-50 dark:bg-zinc-950/60 border border-slate-200/80 dark:border-zinc-800 px-2.5 py-1.5 text-[11px] text-slate-600 dark:text-zinc-300">
          <FleetIcons.Shield className="w-3.5 h-3.5 text-emerald-600 dark:text-emerald-400 shrink-0 mt-0.5" />
          <span className="leading-snug">{currentPortal.accessGuard}</span>
        </div>
      </div>

      {/* Sidebar-Divided Sections */}
      {filteredSections.length === 0 ? (
        <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-xl p-6 text-center">
          <p className="text-xs font-semibold text-slate-700 dark:text-zinc-300">
            {t('project_overview.no_steps_match', 'No workflow steps match your filter')}
          </p>
          <button
            type="button"
            onClick={() => setSearchQuery('')}
            className="mt-2 px-3 py-1 rounded-lg bg-slate-900 dark:bg-zinc-800 text-white text-[11px] font-semibold cursor-pointer"
          >
            {t('common.reset_filter', 'Reset Filter')}
          </button>
        </div>
      ) : (
        <div className="space-y-2.5">
          {filteredSections.map((section) => (
              <section
                key={section.id}
                className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-xl overflow-hidden shadow-2xs"
              >
                {/* Sidebar Group Header */}
                <div className={`px-3 py-2 border-b border-slate-200 dark:border-zinc-800 flex items-center justify-between gap-2 ${theme.sectionBar}`}>
                  <div className="flex items-center gap-2 min-w-0">
                    <StepIcon name={section.icon} className={`w-3.5 h-3.5 shrink-0 ${theme.iconText}`} />
                    <h3 className="text-xs font-bold text-slate-900 dark:text-white truncate">
                      {section.sidebarLabel}
                    </h3>
                  </div>
                  <span className="text-[10px] font-semibold text-slate-500 dark:text-zinc-400 shrink-0">
                    {section.steps.length} {t('project_overview.steps_word', 'Steps')}
                  </span>
                </div>

                {/* Compact Step Rows */}
                <div className="divide-y divide-slate-100 dark:divide-zinc-800">
                  {section.steps.map((step) => {
                    const approvalCls = APPROVAL_BADGE_STYLES[step.approvalType] || APPROVAL_BADGE_STYLES.self;
                    const targetRoute = step.superadminRoute || (step.route.startsWith('/superadmin') ? step.route : null);

                    return (
                      <div key={step.id} className="p-3 hover:bg-slate-50/60 dark:hover:bg-zinc-950/30 transition-colors">
                        {/* Step Header Row */}
                        <div className="flex flex-col md:flex-row md:items-center justify-between gap-1.5">
                          <div className="flex items-start sm:items-center gap-2 min-w-0">
                            <span className={`inline-flex items-center justify-center w-5 h-5 rounded text-[10px] font-bold shrink-0 mt-0.5 sm:mt-0 ${theme.stepNum}`}>
                              {step.stepNum}
                            </span>
                            <div className="flex flex-wrap items-center gap-1.5 min-w-0">
                              <h4 className="text-xs font-bold text-slate-900 dark:text-white leading-snug">
                                {step.title}
                              </h4>
                              <span className="text-[10px] font-medium px-1.5 py-0.5 rounded bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-300 border border-slate-200/80 dark:border-zinc-700">
                                {step.sidebarItem}
                              </span>
                            </div>
                          </div>

                          {/* Approval Badge + Route Controls */}
                          <div className="flex items-center flex-wrap gap-1.5 shrink-0">
                            <span className={`text-[10px] font-semibold px-2 py-0.5 rounded border ${approvalCls}`}>
                              {step.approvalBadge}
                            </span>

                            <code className="text-[10px] font-mono bg-slate-100 dark:bg-zinc-800 border border-slate-200 dark:border-zinc-700 px-1.5 py-0.5 rounded text-blue-600 dark:text-blue-400 max-w-[200px] truncate">
                              {step.route}
                            </code>

                            <button
                              type="button"
                              onClick={() => handleCopyRoute(step.route)}
                              className="inline-flex items-center gap-1 px-1.5 py-0.5 rounded border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 hover:bg-slate-100 dark:hover:bg-zinc-800 text-[10px] font-semibold text-slate-600 dark:text-zinc-300 cursor-pointer"
                              title={t('common.copy', 'Copy')}
                            >
                              <FleetIcons.Copy className="w-3 h-3" />
                              <span>{t('common.copy', 'Copy')}</span>
                            </button>

                            {targetRoute ? (
                              <button
                                type="button"
                                onClick={() => navigate(targetRoute)}
                                className="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-blue-600 hover:bg-blue-700 text-white text-[10px] font-semibold cursor-pointer"
                              >
                                <span>{t('project_overview.open_screen', 'Open')}</span>
                                <FleetIcons.ExternalLink className="w-2.5 h-2.5 text-white" />
                              </button>
                            ) : (
                              <span className="inline-flex items-center gap-1 px-1.5 py-0.5 rounded bg-slate-100 dark:bg-zinc-800 text-slate-500 dark:text-zinc-400 text-[10px] font-medium border border-slate-200 dark:border-zinc-700">
                                <FleetIcons.Lock className="w-2.5 h-2.5" />
                                <span>{t('project_overview.role_portal_only', 'Role Portal')}</span>
                              </span>
                            )}
                          </div>
                        </div>

                        {/* Step Paragraph */}
                        <p className="mt-1.5 text-[11px] text-slate-600 dark:text-zinc-300 leading-snug">
                          {step.paragraph}
                        </p>

                        {/* Compact Bullet Points */}
                        <ul className="mt-1.5 space-y-1 pl-0.5">
                          {step.bullets.map((bullet, bIdx) => (
                            <li key={bIdx} className="flex items-start gap-1.5 text-[11px] text-slate-600 dark:text-zinc-400 leading-snug">
                              <span className="w-1 h-1 rounded-full bg-slate-400 dark:bg-zinc-500 mt-1.5 shrink-0" />
                              <span className="min-w-0 break-words">{bullet}</span>
                            </li>
                          ))}
                        </ul>
                      </div>
                    );
                  })}
                </div>
              </section>
          ))}
        </div>
      )}

      {/* Compact Platform Rules Strip */}
      <div className="bg-white dark:bg-zinc-900 rounded-xl p-3 border border-slate-200 dark:border-zinc-800 shadow-2xs">
        <div className="flex items-center gap-1.5 mb-1.5">
          <FleetIcons.Alert className="w-3.5 h-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
          <h3 className="text-xs font-bold text-slate-900 dark:text-white">
            {t('project_overview.note_title', 'Core System & Governance Rules')}
          </h3>
        </div>
        <ul className="grid grid-cols-1 md:grid-cols-2 gap-1.5 text-[11px] text-slate-600 dark:text-zinc-400">
          <li className="flex items-start gap-1.5">
            <span className="w-1 h-1 rounded-full bg-emerald-500 mt-1.5 shrink-0" />
            <span>{t('project_overview.note1', 'All portals enforce JWT authentication, tenant scoping, and 8-role RBAC capability checks.')}</span>
          </li>
          <li className="flex items-start gap-1.5">
            <span className="w-1 h-1 rounded-full bg-amber-500 mt-1.5 shrink-0" />
            <span>{t('project_overview.note2', 'Key approval gates dispatch instant in-app, email, SMS, and push alerts with delivery logs.')}</span>
          </li>
          <li className="flex items-start gap-1.5">
            <span className="w-1 h-1 rounded-full bg-blue-500 mt-1.5 shrink-0" />
            <span>{t('project_overview.note3', 'SuperAdmin can impersonate Tenant Admin, Advertiser, Govt, Finance, or Technician views for live audits.')}</span>
          </li>
          <li className="flex items-start gap-1.5">
            <span className="w-1 h-1 rounded-full bg-indigo-500 mt-1.5 shrink-0" />
            <span>{t('project_overview.note4', 'Campaign payments clear via public token link or Finance offline entry; Ads start only when Advertiser clicks Start Ad.')}</span>
          </li>
        </ul>
      </div>
    </div>
  );
};
