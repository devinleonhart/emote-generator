module EmoteTools
  extend TailnetMcp::ToolSet

  def self.described(description) = text.merge(description:)

  def self.catalog(input)
    catalog = Catalog.new(input.fetch(:artist, Catalog::DEFAULT_ARTIST))
    catalog.artist_name ? catalog : raise(TailnetMcp::Refused, "Artist not found")
  end

  ARTIST = { artist: described("An id from list_artists; #{Catalog::DEFAULT_ARTIST} if left out") }.freeze

  tool("list_artists", :read, "List the artists, each with the characters they have drawn") do
    Catalog.all.map(&:summary)
  end

  tool("list_characters", :read, "List the characters that an artist's emotes can show",
       ARTIST, required: []) do |input, _|
    catalog(input).characters
  end

  tool("list_parts", :read, "List a character's parts by an artist: heads, eyebrows, eyes and mouths",
       { character: described("A name from list_characters"), **ARTIST }, required: [:character]) do |input, _|
    catalog = catalog(input)
    raise TailnetMcp::Refused, "Character not found" unless catalog.characters.include?(input[:character].downcase)

    catalog.parts(input[:character])
  end

  PARTS = {
    character: described("A name from list_characters"),
    head: described("A head from list_parts"),
    eyebrows: described("Eyebrows from list_parts"),
    eyes: described("Eyes from list_parts"),
    mouth: described("A mouth from list_parts")
  }.freeze

  tool("generate_emote", :read, "Get the address of an emote, a picture of a character with the given parts",
       { **PARTS, **ARTIST }, required: PARTS.keys) do |input, _|
    emote = Emote.find(**input.except(:artist), catalog: catalog(input))
    { url: (emote || raise(TailnetMcp::Refused, "No such character or part")).url }
  end
end
