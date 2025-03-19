import { User } from "./User";

export type Comment = {
  commentable_id: number;
  commentable_type: string;
  body: string;
  user?: User;
}
