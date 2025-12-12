# app/controllers/line_items_controller.rb

class LineItemsController < ApplicationController
  def create
    product = Product.find(params[:product_id])
    @line_item = @cart.line_items.find_by(product_id: product.id)

    if @line_item
      @line_item.quantity += 1
    else
      @line_item = @cart.line_items.build(product: product)
    end

    if @line_item.save
      # Відповідь на запит Turbo Stream
      respond_to do |format|
        # Відповідь HTML для випадків, коли JS вимкнено
        format.html { redirect_to cart_path, notice: "#{product.name} додано до кошика!" }

        # Відповідь Turbo Stream для анімації
        format.turbo_stream do
          # Використовуємо flash.now, щоб повідомлення було доступне тільки для цього запиту
          flash.now[:success] = "#{product.name} додано до кошика!"
          render turbo_stream: [
            # Додаємо повідомлення про успіх (з анімацією)
            turbo_stream.prepend("flash_messages", partial: "layouts/flash_turbo")
            # Тут можна додати оновлення лічильника кошика
          ]
        end
      end
    else
      redirect_to product_path(product), alert: "Не вдалося додати товар до кошика."
    end
  end

  def destroy
    @line_item = LineItem.find(params[:id])
    @line_item.destroy
    redirect_to cart_path, notice: "Позицію успішно видалено."
  end

  private

  def line_item_params
    params.permit(:product_id)
  end
end
