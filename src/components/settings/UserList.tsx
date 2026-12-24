import { useState } from 'react';
import { useUserManagement } from '@/hooks/useUserManagement';
import { useCloudAuth } from '@/context/CloudAuthContext';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import type { UserRole } from '@/types/models';

const roleNames: Record<UserRole, string> = {
  admin: 'Administrateur', manager: 'Gestionnaire', user: 'Utilisateur', readonly: 'Lecture seule',
};

const UserList = ({ isAdmin }: { isAdmin: boolean }) => {
  const { users, loading, error, updateUserRole, savingRole, loadUsers } = useUserManagement();
  const { user: currentUser } = useCloudAuth();
  const [drafts, setDrafts] = useState<Record<string, UserRole>>({});
  if (!isAdmin) return <p>Accès administrateur requis.</p>;
  return <Card>
    <CardHeader>
      <CardTitle>Gestion des utilisateurs</CardTitle>
      <CardDescription>Attribuez un rôle aux comptes confirmés. Les nouveaux utilisateurs créent leur compte sur la page de connexion.</CardDescription>
    </CardHeader>
    <CardContent className="space-y-4">
      {loading && <p>Chargement des utilisateurs…</p>}
      {error && <div role="alert"><p>Impossible de charger les utilisateurs.</p><Button onClick={() => { void loadUsers(); }}>Réessayer</Button></div>}
      {!loading && !error && users.length === 0 && <p>Aucun utilisateur trouvé.</p>}
      {users.map(user => {
        const selected = drafts[user.id] || user.role;
        const ownAdmin = currentUser?.id === user.id && user.role === 'admin';
        const unchanged = user.hasAssignedRole && selected === user.role;
        return <div key={user.id} className="space-y-3 rounded-md border p-4">
          <div><p className="font-medium">{user.name || user.email}</p><p className="text-sm text-muted-foreground">{user.email}</p></div>
          <p className="text-sm">Rôle actuel : {user.hasAssignedRole ? roleNames[user.role] : 'Non attribué'}</p>
          <Label htmlFor={`role-${user.id}`}>Rôle de {user.name || user.email}</Label>
          <Select value={selected} disabled={savingRole || ownAdmin} onValueChange={(value: UserRole) => setDrafts(prev => ({ ...prev, [user.id]: value }))}>
            <SelectTrigger id={`role-${user.id}`}><SelectValue /></SelectTrigger>
            <SelectContent>{Object.entries(roleNames).map(([role, name]) => <SelectItem key={role} value={role}>{name}</SelectItem>)}</SelectContent>
          </Select>
          <Button disabled={savingRole || ownAdmin || !!unchanged} onClick={async () => {
            try {
              await updateUserRole(user.id, selected);
              setDrafts(prev => { const next = { ...prev }; delete next[user.id]; return next; });
            } catch { /* The mutation displays the error; keep the unsaved selection. */ }
          }}>Enregistrer le rôle</Button>
          {ownAdmin && <p className="text-sm text-muted-foreground">Vous ne pouvez pas retirer votre propre accès administrateur.</p>}
        </div>;
      })}
    </CardContent>
  </Card>;
};

export default UserList;