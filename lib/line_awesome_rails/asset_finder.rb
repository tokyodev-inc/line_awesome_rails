module LineAwesomeRails
  class AssetFinder
    SVG_DIRECTORY = File.expand_path(File.join(__dir__, "../../svgs"))
    FILENAMES = Dir.children(SVG_DIRECTORY).to_set.freeze

    def self.find_asset(filename)
      new(filename)
    end

    def self.bundled?(filename)
      FILENAMES.include?(filename)
    end

    def initialize(filename)
      @filename = filename
    end

    def pathname
      Pathname.new File.join(SVG_DIRECTORY, @filename)
    end
  end
end
