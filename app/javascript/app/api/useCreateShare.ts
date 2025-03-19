import { useMutation, useQueryClient } from "@tanstack/react-query";
import { postHeaders } from "./helpers";
import { Share } from "@/models";

const ShareableTypeQueryKeys: Record<string, string> = {
  'Project': 'projects',
  'Document': 'documents',
  'Report': 'reports',
}

export default function useCreateShare() {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: async (newShare: Share) => {
            const response = await fetch('/shares.json', {
                method: 'POST',
                headers: postHeaders(),
                body: JSON.stringify({
                  share: newShare
                }),
            });

            if (!response.ok) {
                throw new Error('Failed to create share');
            }

            return response.json();
        },
        onSuccess: (_, newShare) => {
            const shareableType = ShareableTypeQueryKeys[newShare.shareable_type] 
            queryClient.invalidateQueries({ queryKey: [shareableType] })
            queryClient.invalidateQueries({ queryKey: [shareableType, newShare.shareable_id] })
        },
    })
}
