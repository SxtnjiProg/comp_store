class ReviewsController < ApplicationController
  # Користувач повинен бути авторизований для залишення відгуку
  before_action :authenticate_user!
  before_action :set_product
  before_action :set_review, only: [ :destroy ]

  def create
    @review = @product.reviews.new(review_params)
    @review.user = current_user

    # Перевірка, чи користувач вже залишав відгук на цей товар
    if Review.exists?(product: @product, user: current_user)
      flash[:alert] = "Ви вже залишили відгук на цей товар."
      redirect_to @product and return
    end

    if @review.save
      flash[:notice] = "Ваш відгук успішно додано!"
      # Використовуйте Turbo Stream, якщо ви його використовуєте
      # render turbo_stream: turbo_stream.replace("flash", partial: "layouts/flash")
    else
      flash[:alert] = "Не вдалося додати відгук: #{@review.errors.full_messages.to_sentence}"
    end

    redirect_to @product
  end

  def destroy
    # Перевіряємо, чи поточний користувач є автором відгуку
    if @review.user == current_user
      @review.destroy
      flash[:notice] = "Відгук успішно видалено."
    else
      flash[:alert] = "Ви не можете видалити чужий відгук."
    end

    redirect_to @product
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_review
    @review = @product.reviews.find(params[:id])
  end

  def review_params
    params.require(:review).permit(:rating, :body)
  end
end
