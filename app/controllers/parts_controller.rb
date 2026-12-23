class PartsController < ApplicationController
  before_action :choose_catalog, except: :artists
  before_action :keep_for_a_week

  def index
    render json: @catalog.files
  end

  def show
    render json: @catalog.files(params.expect(:character))
  end

  def characters
    render json: @catalog.characters
  end

  def artists
    render json: Catalog.all.map(&:summary)
  end
end
