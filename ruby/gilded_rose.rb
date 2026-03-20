class Item
  attr_accessor :name, :sell_in, :quality

  def initialize(name, sell_in, quality)
    @name = name
    @sell_in = sell_in
    @quality = quality
  end

  def to_s()
    "#{@name}, #{@sell_in}, #{@quality}"
  end
end

class GildedRose
  def initialize(items)
    @items = items
  end

  def update_quality
    @items.each { |item| updater_for(item).update_quality(item) }
  end

  private

  # MEMO: this is to respect the restraints on the item class; otherwise this could simply include the updater in the item constructor
  def updater_for(item)
    base_name = item.name.sub(/\AConjured[\s_-]*/i, '')
    case base_name
    when "Aged Brie"                               then ItemUpdater::AgedBrie
    when "Sulfuras, Hand of Ragnaros"              then ItemUpdater::Legendary
    when /\ABackstage passes/i                     then ItemUpdater::BackstagePass
    else                                                ItemUpdater::Standard
    end
  end
end

module ItemUpdater
  module Base
    def conjured?(item)
      item.name.match?(/\AConjured[\s_-]*/i)
    end

    def update_quality(_item)
      raise NotImplementedError, "#{name} must implement update_quality"
    end
  end

  module Standard
    extend Base

    def self.update_quality(item)
      rate = item.sell_in <= 0 ? 2 : 1
      rate *= 2 if conjured?(item)
      item.quality = [item.quality - rate, 0].max
      item.sell_in -= 1
    end
  end

  module Legendary
    extend Base

    def self.update_quality(_item)
    end
  end

  module AgedBrie
    extend Base

    # MEMO: some unclarity on if conjured acceleration should be applied to aged food; for now assuming no
    def self.update_quality(item)
      rate = item.sell_in <= 0 ? 2 : 1
      item.quality = [item.quality + rate, 50].min
      item.sell_in -= 1
    end
  end

  module BackstagePass
    extend Base

    # MEMO: some unclarity on if conjured acceleration should be applied to backstage passes; for now assuming no
    def self.update_quality(item)
      if item.sell_in <= 0
        item.quality = 0
      else
        rate = case item.sell_in
        when 1..5 then 3
        when 6..10 then 2
        else 1
        end
        item.quality = [item.quality + rate, 50].min
      end
      item.sell_in -= 1
    end
  end
end
