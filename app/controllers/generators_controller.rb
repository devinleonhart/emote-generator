class GeneratorsController < ApplicationController
  def show
    # nginx lets every answer be kept, which would show one random emote for a week.
    no_store
    @characters = Catalog.all.flat_map(&:characters).uniq.sort
    @character = @characters.include?(params[:character]) ? params[:character] : @characters.sample
    @catalogs = Catalog.with(@character)
    @catalog = @catalogs.find { |catalog| catalog.artist == params[:artist] } || @catalogs.first
    @parts = @catalog ? @catalog.parts(@character) : {}
    @chosen = @parts.transform_values(&:sample)
  end
end
