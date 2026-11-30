import { useCallback } from 'react';
import { useAppDispatch, useAppSelector } from '../../store/hooks.js';
import {
  selectSuperCampaigns,
  selectSuperCampaignsPagination,
  selectSuperApprovals,
  selectSuperSelectedCampaign,
  selectSuperReviewsData,
  selectSuperReviewsLoading,
  fetchCampaignsThunk,
  fetchSuperCampaignThunk,
  fetchApprovalsThunk,
  approveCampaignThunk,
  rejectCampaignThunk,
  shareSuperCampaignPaymentLinkThunk,
  fetchAllReviewsThunk,
  updateReviewStatusThunk,
  exportReviewsThunk,
} from '../../store/slices/superadmin/campaignSlice.js';

export const useSuperCampaign = () => {
  const dispatch = useAppDispatch();
  const campaigns = useAppSelector(selectSuperCampaigns);
  const campaignsPagination = useAppSelector(selectSuperCampaignsPagination);
  const approvals = useAppSelector(selectSuperApprovals);
  const selectedCampaign = useAppSelector(selectSuperSelectedCampaign);
  const reviewsData = useAppSelector(selectSuperReviewsData);
  const reviewsLoading = useAppSelector(selectSuperReviewsLoading);

  const loadCampaigns = useCallback((params) => dispatch(fetchCampaignsThunk(params)).unwrap(), [dispatch]);
  const loadApprovals = useCallback((params) => dispatch(fetchApprovalsThunk(params)).unwrap(), [dispatch]);
  const loadCampaign = useCallback((id) => dispatch(fetchSuperCampaignThunk(id)).unwrap(), [dispatch]);
  const approveCampaign = useCallback((approvalId, reason, campaignId) => dispatch(approveCampaignThunk({ approvalId, reason, campaignId })).unwrap(), [dispatch]);
  const rejectCampaign = useCallback((approvalId, reason, campaignId) => dispatch(rejectCampaignThunk({ approvalId, reason, campaignId })).unwrap(), [dispatch]);
  const sharePaymentLink = useCallback((id, data) => dispatch(shareSuperCampaignPaymentLinkThunk({ id, data })).unwrap(), [dispatch]);
  const loadReviews = useCallback((params) => dispatch(fetchAllReviewsThunk(params)).unwrap(), [dispatch]);
  const updateReviewStatus = useCallback((id, status) => dispatch(updateReviewStatusThunk({ id, status })).unwrap(), [dispatch]);
  const fetchReviewsPage = useCallback((params) => dispatch(exportReviewsThunk(params)).unwrap(), [dispatch]);

  return {
    campaigns,
    campaignsPagination,
    approvals,
    selectedCampaign,
    reviewsData,
    reviewsLoading,
    loadCampaigns,
    loadApprovals,
    loadCampaign,
    approveCampaign,
    rejectCampaign,
    sharePaymentLink,
    loadReviews,
    updateReviewStatus,
    fetchReviewsPage,
  };
};

export default useSuperCampaign;
