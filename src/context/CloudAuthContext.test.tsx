import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { CloudAuthProvider } from './CloudAuthContext';
import { AuthProvider, useAuth } from './AuthContext';
import { useSupabaseAuth } from '@/hooks/useSupabaseAuth';

const mocks = vi.hoisted(() => ({
  listener: null as null | ((event: string, session: unknown) => void),
  getSession: vi.fn(), signOut: vi.fn(), signInWithPassword: vi.fn(), unsubscribe: vi.fn(),
  onAuthStateChange: vi.fn(),
}));
vi.mock('@/integrations/supabase/client', () => ({ supabase: {
  auth: mocks,
  from: () => ({ select: () => ({ eq: () => ({ maybeSingle: async () => ({
    data: { first_name: 'Camille', last_name: 'Martin', permissions: {} }, error: null,
  }) }) }) }),
  rpc: async () => ({ data: 'readonly', error: null }),
} }));
vi.mock('sonner', () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const session = { user: { id: 'test-user', email: 'test@example.test',
  created_at: '2026-01-01', user_metadata: { first_name: 'Camille', last_name: 'Martin' } } };

function Consumers() {
  const cloud = useSupabaseAuth();
  const auth = useAuth();
  return <>
    <div data-testid="cloud">{cloud.loading ? 'loading' : cloud.user?.id || 'signed-out'}</div>
    <div data-testid="profile">{auth.auth.currentUser?.name || 'signed-out'}</div>
    <button onClick={() => { void auth.logout(); }}>Déconnexion</button>
    <button onClick={() => { void auth.login('test@example.test', 'test-password'); }}>Connexion</button>
  </>;
}
function mount() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={client}><CloudAuthProvider><AuthProvider>
    <Consumers /><CloudConsumer />
  </AuthProvider></CloudAuthProvider></QueryClientProvider>);
  return client;
}
function CloudConsumer() { useSupabaseAuth(); return null; }

beforeEach(() => {
  vi.clearAllMocks(); localStorage.clear();
  mocks.getSession.mockResolvedValue({ data: { session: null }, error: null });
  mocks.signOut.mockResolvedValue({ error: null });
  mocks.onAuthStateChange.mockImplementation((listener) => {
    mocks.listener = listener;
    return { data: { subscription: { unsubscribe: mocks.unsubscribe } } };
  });
});
afterEach(cleanup);

describe('Session Cloud partagée', () => {
  it('ignore une ancienne connexion locale et utilise un seul abonnement', async () => {
    localStorage.setItem('authState', JSON.stringify({ isAuthenticated: true,
      currentUser: { id: 'admin-default', role: 'admin' } }));
    mount();
    await waitFor(() => expect(screen.getByTestId('cloud')).toHaveTextContent('signed-out'));
    expect(screen.getByTestId('profile')).toHaveTextContent('signed-out');
    expect(mocks.onAuthStateChange).toHaveBeenCalledTimes(1);
  });
  it('met à jour les pages et le profil après la connexion Cloud', async () => {
    mocks.signInWithPassword.mockImplementation(async () => {
      mocks.listener?.('SIGNED_IN', session);
      return { data: { session }, error: null };
    });
    mount();
    await waitFor(() => expect(screen.getByTestId('cloud')).toHaveTextContent('signed-out'));
    fireEvent.click(screen.getByText('Connexion', { exact: true }));
    await waitFor(() => expect(screen.getByTestId('cloud')).toHaveTextContent('test-user'));
    expect(screen.getByTestId('profile')).toHaveTextContent('Camille Martin');
    expect(mocks.signInWithPassword).toHaveBeenCalledWith({ email: 'test@example.test', password: 'test-password' });
  });
  it('déconnecte Cloud, le profil et vide le cache après succès', async () => {
    mocks.getSession.mockResolvedValue({ data: { session }, error: null });
    const client = mount();
    await waitFor(() => expect(screen.getByTestId('cloud')).toHaveTextContent('test-user'));
    client.setQueryData(['private-data'], { private: true });
    fireEvent.click(screen.getByText('Déconnexion', { exact: true }));
    await waitFor(() => expect(screen.getByTestId('cloud')).toHaveTextContent('signed-out'));
    expect(screen.getByTestId('profile')).toHaveTextContent('signed-out');
    expect(mocks.signOut).toHaveBeenCalledTimes(1);
    expect(client.getQueryData(['private-data'])).toBeUndefined();
  });
  it('conserve la session si la déconnexion Cloud échoue', async () => {
    mocks.getSession.mockResolvedValue({ data: { session }, error: null });
    mocks.signOut.mockResolvedValue({ error: new Error('offline') });
    mount();
    await waitFor(() => expect(screen.getByTestId('cloud')).toHaveTextContent('test-user'));
    fireEvent.click(screen.getByText('Déconnexion', { exact: true }));
    await waitFor(() => expect(mocks.signOut).toHaveBeenCalledTimes(1));
    expect(screen.getByTestId('cloud')).toHaveTextContent('test-user');
    expect(screen.getByTestId('profile')).toHaveTextContent('Camille Martin');
  });
  it('ne rétablit pas une session périmée après un événement de déconnexion', async () => {
    let resolveSession: (value: unknown) => void;
    mocks.getSession.mockImplementation(() => new Promise(resolve => { resolveSession = resolve; }));
    mount();
    await act(async () => {
      mocks.listener?.('SIGNED_OUT', null);
      resolveSession!({ data: { session }, error: null });
    });
    expect(screen.getByTestId('cloud')).toHaveTextContent('signed-out');
    expect(screen.getByTestId('profile')).toHaveTextContent('signed-out');
  });
});