import useCreateComment from "@/api/useCreateComment";
import { Button } from "@/ui/button";
import { Card, CardHeader, CardTitle, CardContent } from "@/ui/card";
import { Input } from '@/ui/input'
import { format } from "date-fns";
import { Avatar, AvatarFallback, AvatarImage } from "@/ui/avatar"
import { FileText } from "lucide-react";
import React, { useState } from "react";

type Props = {
  commentable: any;
  commentableType: string;
}

export default function Commment({ commentable, commentableType }: Props) {
    const [commentBody, setCommentBody] = useState('');
    const { mutate: createComment } = useCreateComment();

    return (
      <Card className="bg-gray-800 border-gray-700 mb-6 text-white">
        <CardHeader>
          <CardTitle className="text-2xl flex items-center mb-3"><FileText className="w-10 h-10 mr-2" />Comments</CardTitle>
        </CardHeader>
        <CardContent>
          {!commentable.comments?.length ? <div className="text-white">No comments yet.</div> : commentable.comments.map((comment) => (
              <div key={comment.id} className="bg-gray-700 p-4 rounded mb-4">
                  <div className="flex items-center justify-between">
                      <div className="flex items-center space-x-2">
                          <Avatar>
                              <AvatarImage src={comment.user.avatar_url} alt={comment.user.name} />
                              <AvatarFallback>{comment.user.name.charAt(0)}</AvatarFallback>
                          </Avatar>
                          <div>
                              <p className="font-medium">{comment.user.name}</p>
                              <p className="text-sm text-gray-400">{comment.user.email}</p>
                          </div>
                      </div>
                      <div className="text-sm text-gray-400">{format(new Date(comment.created_at), 'MMMM dd, yyyy HH:mm')}</div>
                  </div>
                  <div className="mt-2">
                      {comment.body}
                  </div>
              </div>
          ))}

          <div className="flex space-x-2">
              <Input
                  placeholder="User email"
                  value={commentBody}
                  onChange={(e) => setCommentBody(e.target.value)}
                    className="bg-gray-700 text-white border-gray-600"
                />

                <Button onClick={() => {
                  createComment({ body: commentBody, commentable_id: commentable.id, commentable_type: commentableType }, {
                    onSuccess: () => {
                      setCommentBody('');
                      }
                    });
                  }}>Add</Button>

          </div>
        </CardContent>
      </Card>
  )
}
