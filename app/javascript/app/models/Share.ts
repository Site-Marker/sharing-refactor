export type ShareRole = 'admin' | 'collaborator' | 'reviewer' | 'reader'

export type Share = {
  user_id: number;
  shareable_id: number;
  shareable_type: string;
  role: ShareRole;
}
