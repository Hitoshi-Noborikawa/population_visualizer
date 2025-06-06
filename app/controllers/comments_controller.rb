class CommentsController < ApplicationController
  def create
    @comment = Comment.new(comment_params)

    if @comment.save
      flash[:notice] = 'コメントを投稿しました。'
      redirect_back fallback_location: root_path
    else
      flash[:alert] = @comment.errors.full_messages.join(', ')
      redirect_back fallback_location: root_path
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:commentable_type, :commentable_id, :name, :email, :content)
  end
end
