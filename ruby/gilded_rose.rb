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

class GildedRoseItem < Item
  def self.conjured?(item)
    @conjured ||= item.name.match?(/\AConjured\s+/i) || false
  end

  def self.update_quality(item)
    raise NotImplementedError, "Subclasses must implement this method"
  end
end

class StandardItem < GildedRoseItem

  # standard item quality decreases by 1 or 2 if past sell-by date, and doubles if conjured
  def self.update_quality(item)
    rate = item.sell_in <= 0 ? 2 : 1
    rate *= 2 if conjured?(item)
    item.quality = [item.quality - rate, 0].max
    item.sell_in -= 1
  end
end

class LegendaryItem < GildedRoseItem

  # legendary item: quality and sell_in never change
  def self.update_quality(_item)
  end
end

class AgedFoodItem < GildedRoseItem

  # aged food quality increases by 1 or 2 if past sell-by date
  def self.update_quality(item)
    # MEMO: unclear if conjured acceleration should be applied to aged food; for now assuming no
    rate = item.sell_in <= 0 ? 2 : 1
    item.quality = [item.quality + rate, 50].min
    item.sell_in -= 1
  end
end

class BackstagePassItem < GildedRoseItem

  # backstage pass quality increases by 1, 2, or 3 if within 10, 5, or 1 days of the concert
  def self.update_quality(item)
    if item.sell_in <= 0
      item.quality = 0
    else
    # MEMO: unclear if conjured acceleration should be applied to backstage passes; for now assuming no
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

class GildedRose
  def initialize(items)
    @items = items
  end

  def update_quality
    @items.each { |item| item_type_class(item).update_quality(item) }
  end

  private

  # MEMO: this is to respect the restraints on the item type class; otherwise this could simply include the item type in the item constructor
  def item_type_class(item)
    base_name = item.name.sub(/\AConjured\s+/i, '')
    case base_name
    when "Aged Brie"                               then AgedFoodItem
    when "Sulfuras, Hand of Ragnaros"              then LegendaryItem
    when /\ABackstage passes/i                     then BackstagePassItem
    else                                                StandardItem
    end
  end
end
