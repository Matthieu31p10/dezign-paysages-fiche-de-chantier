# Architecture rules

- Import the generated Cloud client and generated database types directly; the Cloud schema now defines application tables and role functions, so no legacy contract alias or second client is needed.
- Mount one CloudAuthProvider inside QueryClientProvider; useSupabaseAuth and AuthContext consume it so menus, protected pages and sign-out share one Cloud session.