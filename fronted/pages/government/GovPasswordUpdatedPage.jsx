import React from 'react';
import { useTranslation } from '../../hooks/useTranslation';
import { useNavigate, Link } from 'react-router-dom';
import { FleetIcons } from '../../components/FleetIcons';
import { Breadcrumb } from '../../components/ui/Breadcrumb';

export const GovPasswordUpdatedPage = () => {
  const { t } = useTranslation();
  const navigate = useNavigate();

  return (
    <div className="w-full max-w-xl mx-auto py-12 space-y-6 text-center animate-in fade-in duration-200">
      <Breadcrumb
        items={[
          { label: t('nav.government', 'Government'), path: '/government/dashboard' },
          { label: t('nav.profile', 'Profile'), path: '/government/profile' },
          { label: t('gov.password.updated_title', 'Password Updated') },
        ]}
        className="mb-4 justify-center"
      />

      <div className="w-20 h-20 rounded-3xl bg-emerald-100 dark:bg-emerald-950/40 border-2 border-emerald-300 dark:border-emerald-800 text-emerald-600 dark:text-emerald-400 flex items-center justify-center mx-auto shadow-lg shadow-emerald-500/10">
        <FleetIcons.Check className="w-10 h-10 stroke-[2.5]" />
      </div>

      <div>
        <h1 className="text-2xl sm:text-3xl font-black text-slate-900 dark:text-white tracking-tight">{t('gov.password.updated_title')}</h1>
        <p className="text-xs sm:text-sm text-slate-500 dark:text-zinc-400 font-medium mt-2 max-w-md mx-auto">
          {t('ag.government.govpasswordupdatedpage.your_government_administrative_credentials_h', 'Your government administrative credentials have been updated in the VMOVEXA directory. Use your new password for all subsequent logins.')}
        </p>
      </div>

      <div className="p-4 rounded-xl bg-slate-50 dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 text-xs text-slate-600 dark:text-zinc-300 max-w-md mx-auto">
        <span>{t('gov.password.updated_desc')}</span>
      </div>

      <div className="pt-4 flex flex-col sm:flex-row items-center justify-center gap-3">
        <button
          onClick={() => navigate('/government/profile')}
          className="w-full sm:w-auto px-8 py-3 rounded-xl bg-slate-900 hover:bg-slate-800 dark:bg-zinc-100 dark:text-zinc-900 dark:hover:bg-white text-white text-xs font-bold transition-all shadow-sm cursor-pointer"
        >
          {t('ag.government.govpasswordupdatedpage.back_to_officer_profile', 'Back to Officer Profile')}
        </button>
        <Link
          to="/government/dashboard"
          className="w-full sm:w-auto px-6 py-3 rounded-xl border border-slate-200 dark:border-zinc-800 hover:bg-slate-50 dark:hover:bg-zinc-800 text-slate-700 dark:text-zinc-300 text-xs font-bold transition-all"
        >
          {t('ag.government.govpasswordupdatedpage.go_to_dashboard', 'Go to Dashboard')}
        </Link>
      </div>
    </div>
  );
};

export default GovPasswordUpdatedPage;
