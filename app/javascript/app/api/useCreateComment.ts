import { useMutation, useQueryClient } from "@tanstack/react-query";
import { postHeaders } from "./helpers";
import { Comment } from "@/models/Comment";

const CommentableTypeQueryKeys: Record<string, string> = {
  'Document': 'documents',
  'Report': 'reports',
}

export default function useCreateComment() {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: async (comment: Comment) => {
            const response = await fetch('/comments.json', {
                method: 'POST',
                headers: postHeaders(),
                body: JSON.stringify({
                  comment
                }),
            });

            if (!response.ok) {
                throw new Error('Failed to create comment');
            }

            return response.json();
        },
        onSuccess: (_, comment) => {
            const shareableType = CommentableTypeQueryKeys[comment.commentable_type] 
            queryClient.invalidateQueries({ queryKey: [shareableType] })
            queryClient.invalidateQueries({ queryKey: [shareableType, comment.commentable_id] })
        },
    })
}
