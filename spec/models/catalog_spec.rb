require "rails_helper"

RSpec.describe Catalog do
  subject(:catalog) { described_class.new }

  it "lists characters, parts and files" do
    expect(catalog.characters).to eq(%w[ada ben])
    expect(catalog.parts("ada")).to eq(Parts::NAMES.transform_values(&:sort))
    expect(catalog.files.size).to eq(16)
    expect(catalog.files("ada")).to all(start_with("ada_"))
    expect(catalog.files("ad")).to eq([])
  end

  it "ignores what is not a part" do
    ["notes.txt", "ada_nose_big.png", "ada_head.png", "ADA_head_x.png", "ada_head_a b.png", "ada_head_x.png.bak",
     ".ada_head_x.png"].each { |name| FileUtils.touch(drawn.join(name)) }
    drawn.join("ada_head_directory.png").mkpath

    expect(catalog.files.size).to eq(16)
  end

  it "notices an added and a removed file" do
    catalog.files
    draw_part("cy_head_normal.png")
    expect(catalog.characters).to eq(%w[ada ben cy])
    drawn.join("cy_head_normal.png").delete
    expect(catalog.characters).to eq(%w[ada ben])
  end

  it "finds names in any case, and nothing for others" do
    expect(catalog.path("ADA", "head", "Normal")).to eq(drawn.join("ada_head_normal.png"))
    ["../outside/secret", "./ada", "ada/", "", "nobody", "ada\0", "ada\n"].each do |name|
      expect(catalog.path(name, "head", "normal")).to be_nil
      expect(catalog.files(name)).to eq([])
    end
    expect(catalog.path("ada", "nose", "normal")).to be_nil
    expect(catalog.path("ada", "head", "../head_normal")).to be_nil
  end

  describe "artists" do
    before do
      draw_character("ada", artist: "b")
      draw_part("dot_head_normal.png", artist: "b")
    end

    it "keeps the parts of each apart" do
      expect(described_class.all.map(&:artist_name)).to eq(%w[Nekonny Berry])
      expect(described_class.new("B").characters).to eq(%w[ada dot])
      expect(catalog.characters).to eq(%w[ada ben])
      expect(described_class.new("b").path("ada", "head", "normal")).to eq(drawn("b").join("ada_head_normal.png"))
    end

    it "knows who has drawn a character" do
      expect(%w[ada ben dot nobody].map { |name| described_class.with(name).map(&:artist) })
        .to eq([%w[n b], %w[n], %w[b], []])
    end

    it "has nothing for others, or without a directory" do
      ["cache", "../outside", "outside", "", ".", "n/", "n\0", "nekonny"].each do |name|
        expect(described_class.new(name).files).to eq([])
      end
      drawn("b").rmtree
      expect(described_class.new("b").files).to eq([])
    end

    it "ignores parts that lie outside an artist's directory" do
      FileUtils.cp(drawn.join("ada_head_normal.png"), emotes.join("eve_head_normal.png"))

      expect(described_class.all.flat_map(&:characters)).not_to include("eve")
    end
  end
end
