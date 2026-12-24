import { useLocation, Navigate, Outlet } from 'react-router-dom';
import { useSupabaseAuth } from '@/hooks/useSupabaseAuth';
import { ReactElement } from 'react';
import { PageLoadingFallback } from '@/components/common/LoadingFallback';
import { useAuth } from '@/context/AuthContext';
import { usePermissions } from '@/context/PermissionsContext';
import { getRoutePermission } from '@/utils/permissions';

interface ProtectedRouteProps {
  element?: ReactElement;
}

const ProtectedRoute = ({ element }: ProtectedRouteProps) => {
  const { user, loading } = useSupabaseAuth();
  const location = useLocation();
  const { permissionsLoading, hasAssignedRole } = useAuth();
  const { hasPermission } = usePermissions();

  // Show loading state while checking authentication
  if (loading) {
    return <PageLoadingFallback />;
  }

  // Redirect to login if not authenticated
  if (!user) {
    return <Navigate to="/login" state={{ from: location }} replace />;
  }

  if (permissionsLoading) return <PageLoadingFallback />;
  const permission = getRoutePermission(location.pathname);
  if (!hasAssignedRole || (permission && !hasPermission(permission))) {
    return <Navigate to="/unauthorized" replace />;
  }

  // If an element is provided, return it
  if (element) {
    return element;
  }

  // Otherwise, render the child routes
  return <Outlet />;
};

export default ProtectedRoute;
