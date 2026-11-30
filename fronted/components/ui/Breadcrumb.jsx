import React from 'react';
import { useTranslation } from '../../hooks/useTranslation';
import { Link, useLocation } from 'react-router-dom';
import { FleetIcons } from '../FleetIcons';

const itemPath = (item) => item?.path || item?.to || item?.href;

/** Keep every Government portal breadcrumb on the same vocabulary as its sidebar. */
export const normalizeGovernmentBreadcrumbs = (items, pathname, t = (_key, fallback) => fallback) => {
  if (!pathname?.startsWith('/government') || !Array.isArray(items) || items.length === 0) return items;

  const root = {
    ...items[0],
    label: t('nav.government', 'Government'),
    path: '/government/dashboard',
    icon: FleetIcons.Dashboard,
  };
  const current = (label) => ({ label });
  const linked = (label, path) => ({ label, path });
  const publicCampaigns = t('nav.public_campaigns', 'Public Campaigns');
  const emergencyBroadcasts = t('gov.emergency.emergency_broadcasts', 'Emergency Broadcasts');
  const findLabel = (path, fallback) => items.find((item) => itemPath(item) === path)?.label || fallback;
  const decodedSegment = (index) => {
    try { return decodeURIComponent(pathname.split('/')[index] || ''); } catch { return pathname.split('/')[index] || ''; }
  };

  const exact = {
    '/government/campaigns': publicCampaigns,
    '/government/analytics': t('nav.transit_analytics', 'Transit Analytics'),
    '/government/tracking': t('nav.tracking', 'Live Tracking'),
    '/government/reports': t('rbac.feature.government.reports', 'Compliance Reports'),
    '/government/billing': t('gov.billing.breadcrumb', 'Billing & Invoices'),
    '/government/notifications': t('gov.notifications.breadcrumb', 'Critical Alerts'),
    '/government/profile': t('superadmin.government.tab_profile', 'Agency Profile'),
    '/government/settings': t('gov.account.title', 'Account Settings'),
    '/government/help': t('nav.help_docs', 'Help & Documentation'),
    '/government/privacy': t('common.privacy_policy', 'Privacy Policy'),
    '/government/terms': t('common.terms_conditions', 'Terms & Conditions'),
    '/government/emergency': emergencyBroadcasts,
  };
  if (exact[pathname]) return [root, current(exact[pathname])];

  if (pathname === '/government/campaigns/create') {
    return [root, linked(publicCampaigns, '/government/campaigns'), current(items.at(-1)?.label || t('gov.campaigns.create_broadcast', 'Create Public Broadcast'))];
  }
  if (pathname === '/government/campaigns/create/success') {
    return [root, linked(publicCampaigns, '/government/campaigns'), current(t('gov.campaigns.submitted', 'Campaign Submitted'))];
  }

  const campaignMatch = pathname.match(/^\/government\/campaigns\/([^/]+)(?:\/(analytics|record-payment))?$/);
  if (campaignMatch) {
    const detailPath = `/government/campaigns/${campaignMatch[1]}`;
    const detailLabel = findLabel(detailPath, !campaignMatch[2] ? (items.at(-1)?.label || decodedSegment(3)) : decodedSegment(3));
    const chain = [root, linked(publicCampaigns, '/government/campaigns')];
    if (!campaignMatch[2]) return [...chain, current(detailLabel)];
    chain.push(linked(detailLabel, detailPath));
    return [...chain, current(campaignMatch[2] === 'analytics'
      ? t('advertiser.analytics.breadcrumb', 'Campaign Analytics')
      : t('gov.billing.record_sanction', 'Record Treasury / Sanction'))];
  }

  if (pathname === '/government/emergency/new' || pathname === '/government/emergency/create') {
    return [root, linked(emergencyBroadcasts, '/government/emergency'), current(t('gov.emergency.new_broadcast', 'New Emergency Broadcast'))];
  }
  const emergencyMatch = pathname.match(/^\/government\/emergency\/([^/]+)(?:\/(edit))?$/);
  if (emergencyMatch) {
    const detailPath = `/government/emergency/${emergencyMatch[1]}`;
    const detailLabel = findLabel(detailPath, !emergencyMatch[2] ? (items.at(-1)?.label || decodedSegment(3)) : decodedSegment(3));
    const chain = [root, linked(emergencyBroadcasts, '/government/emergency')];
    if (!emergencyMatch[2]) return [...chain, current(detailLabel)];
    return [...chain, linked(detailLabel, detailPath), current(t('gov.emergency.edit_broadcast', 'Edit Broadcast'))];
  }

  const profileRoutes = {
    '/government/profile/account': t('gov.account.title', 'Account Settings'),
    '/government/profile/security': t('gov.password.title', 'Change Password'),
    '/government/profile/security/success': t('gov.password.updated_title', 'Password Updated'),
    '/government/profile/notifications': t('gov.profile.notification_settings', 'Notification Settings'),
  };
  if (profileRoutes[pathname]) {
    return [root, linked(t('superadmin.government.tab_profile', 'Agency Profile'), '/government/profile'), current(profileRoutes[pathname])];
  }
  const settingsRoutes = {
    '/government/settings/security': t('gov.password.title', 'Change Password'),
    '/government/settings/security/success': t('gov.password.updated_title', 'Password Updated'),
    '/government/settings/notifications': t('gov.profile.notification_settings', 'Notification Settings'),
  };
  if (settingsRoutes[pathname]) {
    return [root, linked(t('gov.account.title', 'Account Settings'), '/government/settings'), current(settingsRoutes[pathname])];
  }
  const helpRoutes = {
    '/government/help/new': t('ag.shared.createsupportticketpage.raise_support_ticket', 'Raise Support Ticket'),
    '/government/help/history': t('gov.support.title', 'Support History'),
  };
  if (helpRoutes[pathname]) {
    return [root, linked(t('nav.help_docs', 'Help & Documentation'), '/government/help'), current(helpRoutes[pathname])];
  }

  return [root, ...items.slice(1)];
};

/**
 * Standard Global Breadcrumb UI matching TenantsListPage.jsx style.
 *
 * Example usage:
 * <Breadcrumb
 *   items={[
 *     { label: 'Super Admin', path: '/superadmin/dashboard', icon: FleetIcons.Dashboard },
 *     { label: 'Tenants Directory', path: '/superadmin/tenants' },
 *     { label: 'Tenant Details' }, // current active page (no path)
 *   ]}
 * />
 */
export const Breadcrumb = ({ items = [], className = '' }) => {
  const { t } = useTranslation();
  const { pathname } = useLocation();
  if (!items || items.length === 0) return null;
  const normalizedItems = normalizeGovernmentBreadcrumbs(items, pathname, t);

  return (
    <nav
      aria-label={t('ag.shared.breadcrumb.breadcrumb', 'Breadcrumb')}
      className={`flex items-center flex-wrap gap-1.5 sm:gap-2 text-xs font-semibold text-slate-500 dark:text-zinc-400 ${className}`}
    >
      {normalizedItems.map((item, index) => {
        const isLast = index === normalizedItems.length - 1;
        const IconComponent = item.icon || (index === 0 ? FleetIcons.Dashboard : null);

        const targetPath = itemPath(item);

        return (
          <React.Fragment key={index}>
            {index > 0 && (
              <span className="text-slate-300 dark:text-zinc-600 select-none">/</span>
            )}

            {isLast || (!targetPath && !item.onClick) ? (
              <span className="text-slate-900 dark:text-white font-bold truncate max-w-[200px] sm:max-w-none">
                {item.label}
              </span>
            ) : targetPath ? (
              <Link
                to={targetPath}
                onClick={item.onClick}
                className="text-blue-600 dark:text-blue-400 hover:underline flex items-center gap-1 transition-colors cursor-pointer"
              >
                {IconComponent && <IconComponent className="w-3.5 h-3.5 shrink-0" />}
                <span className="truncate max-w-[140px] sm:max-w-none">{item.label}</span>
              </Link>
            ) : (
              <button
                type="button"
                onClick={item.onClick}
                className="text-blue-600 dark:text-blue-400 hover:underline flex items-center gap-1 transition-colors cursor-pointer bg-transparent border-0 p-0 font-semibold text-xs text-left"
              >
                {IconComponent && <IconComponent className="w-3.5 h-3.5 shrink-0" />}
                <span className="truncate max-w-[140px] sm:max-w-none">{item.label}</span>
              </button>
            )}
          </React.Fragment>
        );
      })}
    </nav>
  );
};

export default Breadcrumb;
