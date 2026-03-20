# frozen_string_literal: true

require File.join(File.dirname(__FILE__), 'gilded_rose')

RSpec.describe GildedRose do
  # ---------------------------------------------------------------------------
  # Shared building blocks: item factories and subject
  # ---------------------------------------------------------------------------

  def build_item(name:, sell_in:, quality:)
    Item.new(name, sell_in, quality)
  end

  # Default items – override individual lets in nested contexts to customise values.
  let(:normal_item)          { build_item(name: 'normal item', sell_in: 5, quality: 10) }
  let(:conjured_normal_item) { build_item(name: 'conjured normal item', sell_in: 5, quality: 10) }
  let(:aged_brie)            { build_item(name: 'Aged Brie', sell_in: 5, quality: 10) }
  let(:sulfuras)             { build_item(name: 'Sulfuras, Hand of Ragnaros', sell_in: 0, quality: 80) }
  let(:backstage_pass)      { build_item(name: 'Backstage passes to a TAFKAL80ETC concert', sell_in: 15, quality: 10) }

  # All items are defined by default as performance of these tests is not expected to be an issue; so simplicity is preferred.
  # If performance becomes an issue, we can specify the items with an overwriting let(:items) for the target test.
  let(:items) { [normal_item, conjured_normal_item, aged_brie, sulfuras, backstage_pass] }

  subject(:gilded_rose) { described_class.new(items) }

  # ---------------------------------------------------------------------------
  # Shared examples: reusable expectations aligned to requirements
  # ---------------------------------------------------------------------------

  # Pass item: (name unchanged after update; item is the let name as a symbol, resolved in the example).
  shared_examples 'preserves item name' do |item:|
    it 'does not change the item name' do
      item_under_test = send(item)
      current_name = item_under_test.name
      gilded_rose.update_quality
      expect(item_under_test.name).to eq(current_name)
    end
  end

  # Pass item: (sell_in after one day; item is the let name as a symbol).
  shared_examples 'decreases sell_in by 1' do |item:|
    it 'decreases sell_in by 1' do
      item_under_test = send(item)
      current_sell_in = item_under_test.sell_in
      gilded_rose.update_quality
      expect(item_under_test.sell_in).to eq(current_sell_in - 1)
    end
  end

  shared_examples 'sell_in remains at 0' do |item:|
    it 'does not change sell_in' do
      item_under_test = send(item)
      gilded_rose.update_quality
      expect(item_under_test.sell_in).to eq(0)
    end
  end

  shared_examples 'quality is never negative' do |item:|
    it 'does not set quality below 0' do
      item_under_test = send(item)
      gilded_rose.update_quality
      expect(item_under_test.quality).to be >= 0
    end
  end

  shared_examples 'quality does not exceed 50' do |item:|
    it 'does not set quality above 50' do
      item_under_test = send(item)
      gilded_rose.update_quality
      expect(item_under_test.quality).to be <= 50
    end
  end

  shared_examples 'quality remains unchanged' do |item:|
    it 'does not change quality' do
      item_under_test = send(item)
      current_quality = item_under_test.quality
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(current_quality)
    end
  end

  shared_examples 'quality is 0' do |item:|
    it 'sets quality to 0' do
      item_under_test = send(item)
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(0)
    end
  end

  shared_examples 'quality increases by 1' do |item:|
    it 'increases quality by 1' do
      item_under_test = send(item)
      current_quality = item_under_test.quality
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(current_quality + 1)
    end
  end

  shared_examples 'quality increases by 2' do |item:|
    it 'increases quality by 2' do
      item_under_test = send(item)
      current_quality = item_under_test.quality
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(current_quality + 2)
    end
  end

  shared_examples 'quality increases by 3' do |item:|
    it 'increases quality by 3' do
      item_under_test = send(item)
      current_quality = item_under_test.quality
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(current_quality + 3)
    end
  end

  shared_examples 'quality decreases by 2' do |item:|
    it 'decreases quality by 2' do
      item_under_test = send(item)
      current_quality = item_under_test.quality
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(current_quality - 2)
    end
  end

  shared_examples 'quality decreases by 4' do |item:|
    it 'decreases quality by 4' do
      item_under_test = send(item)
      current_quality = item_under_test.quality
      gilded_rose.update_quality
      expect(item_under_test.quality).to eq(current_quality - 4)
    end
  end
  # ---------------------------------------------------------------------------
  # Requirement: System stores items and updates them (intro)
  # ---------------------------------------------------------------------------

  describe 'initialization' do
    it 'creates a new GildedRose instance with the correct items' do
      expect(gilded_rose).to be_a(described_class)
      expect(gilded_rose.instance_variable_get(:@items)).to be_an(Array)
      expect(gilded_rose.instance_variable_get(:@items).all? { |item| item.is_a?(Item) }).to be true
    end

    context 'when no items are provided' do
      let(:items) { [] }

      it 'creates a new GildedRose instance with no items' do
        expect(gilded_rose).to be_a(described_class)
        expect(gilded_rose.instance_variable_get(:@items)).to be_an(Array)
        expect(gilded_rose.instance_variable_get(:@items)).to be_empty
        expect{gilded_rose.update_quality}.not_to raise_error
      end
    end
  end

  describe '#update_quality' do
    describe 'item names behaviour' do
      include_examples 'preserves item name', item: :normal_item
      include_examples 'preserves item name', item: :conjured_normal_item
      include_examples 'preserves item name', item: :aged_brie
      include_examples 'preserves item name', item: :sulfuras
      include_examples 'preserves item name', item: :backstage_pass
    end

    describe 'sell_in behaviour' do
      context '3 days before sell-by date' do
        let(:normal_item) { build_item(name: 'normal item', sell_in: 3, quality: 10) }
        let(:conjured_normal_item) { build_item(name: 'conjured normal item', sell_in: 3, quality: 10) }
        let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 3, quality: 10) }
        let(:backstage_pass) { build_item(name: 'Backstage passes to a TAFKAL80ETC concert', sell_in: 3, quality: 10) }
        let(:sulfuras) { build_item(name: 'Sulfuras, Hand of Ragnaros', sell_in: 0, quality: 80) }

        include_examples 'decreases sell_in by 1', item: :normal_item
        include_examples 'decreases sell_in by 1', item: :conjured_normal_item
        include_examples 'decreases sell_in by 1', item: :aged_brie
        include_examples 'decreases sell_in by 1', item: :backstage_pass
        include_examples 'sell_in remains at 0', item: :sulfuras
      end

      context 'sell-by is 0' do
        let(:normal_item) { build_item(name: 'normal item', sell_in: 0, quality: 10) }
        let(:conjured_normal_item) { build_item(name: 'conjured normal item', sell_in: 0, quality: 10) }
        let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 0, quality: 10) }
        let(:backstage_pass) { build_item(name: 'Backstage passes to a TAFKAL80ETC concert', sell_in: 0, quality: 10) }
        let(:sulfuras) { build_item(name: 'Sulfuras, Hand of Ragnaros', sell_in: 0, quality: 80) }

        include_examples 'decreases sell_in by 1', item: :normal_item
        include_examples 'decreases sell_in by 1', item: :conjured_normal_item
        include_examples 'decreases sell_in by 1', item: :aged_brie
        include_examples 'decreases sell_in by 1', item: :backstage_pass
        include_examples 'sell_in remains at 0', item: :sulfuras
      end
    end

    describe 'quality behaviour' do
      describe 'quality bounds' do
        context 'when quality would go negative' do
          let(:normal_item) { build_item(name: 'normal item', sell_in: 1, quality: 0) }

          include_examples 'quality is never negative', item: :normal_item
        end

        context 'when quality would exceed 50' do
          let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 5, quality: 50) }
          let(:backstage_pass) { build_item(name: 'Backstage passes to a TAFKAL80ETC concert', sell_in: 5, quality: 50) }

          include_examples 'quality does not exceed 50', item: :aged_brie
          include_examples 'quality does not exceed 50', item: :backstage_pass
        end

        context 'Sulfuras' do
          let(:sulfuras) { build_item(name: 'Sulfuras, Hand of Ragnaros', sell_in: 0, quality: 80) }

          include_examples 'quality remains unchanged', item: :sulfuras
        end
      end

      describe 'Aged Brie quality behaviour' do
        context 'before sell-by' do
          let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 5, quality: 10) }

          include_examples 'quality increases by 1', item: :aged_brie
        end

        context 'after sell-by' do
          let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 0, quality: 10) }

          include_examples 'quality increases by 2', item: :aged_brie
        end

        context 'at quality 50, before sell-by' do
          let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 5, quality: 50) }

          include_examples 'quality does not exceed 50', item: :aged_brie
        end

        context 'at quality 50, after sell-by' do
          let(:aged_brie) { build_item(name: 'Aged Brie', sell_in: 0, quality: 50) }

          include_examples 'quality does not exceed 50', item: :aged_brie
        end
      end

      describe 'Sulfuras, Hand of Ragnaros quality behaviour' do
        include_examples 'quality remains unchanged', item: :sulfuras
      end

      # ---------------------------------------------------------------------------
      # Requirement: Backstage passes – Quality increases as SellIn approaches;
      # +2 when <=10 days, +3 when <=5 days; drops to 0 after concert
      # ---------------------------------------------------------------------------

      shared_examples 'backstage pass quality behaviour' do |item_name: 'Backstage passes to a TAFKAL80ETC concert'|
        context 'when more than 10 days left' do
          let(:backstage_pass) { build_item(name: item_name, sell_in: 11, quality: 10) }

          include_examples 'quality increases by 1', item: :backstage_pass
        end

        context 'when 10 days or less (e.g. 10)' do
          let(:backstage_pass) { build_item(name: item_name, sell_in: 10, quality: 10) }

          include_examples 'quality increases by 2', item: :backstage_pass
        end

        context 'when 5 days or less (e.g. 5)' do
          let(:backstage_pass) { build_item(name: item_name, sell_in: 5, quality: 10) }

          include_examples 'quality increases by 3', item: :backstage_pass
        end

        context 'when 1 day left' do
          let(:backstage_pass) { build_item(name: item_name, sell_in: 1, quality: 10) }

          include_examples 'quality increases by 3', item: :backstage_pass
        end

        context 'after the concert (sell_in 0)' do
          let(:backstage_pass) { build_item(name: item_name, sell_in: 0, quality: 20) }

          include_examples 'quality is 0', item: :backstage_pass
        end

        context 'at quality 50 with 5 days left' do
          let(:backstage_pass) { build_item(name: item_name, sell_in: 5, quality: 50) }

          include_examples 'quality does not exceed 50', item: :backstage_pass
        end
      end

      describe 'Backstage passes' do
        include_examples 'backstage pass quality behaviour'
      end

      # ---------------------------------------------------------------------------
      # Requirement: Conjured items degrade in Quality twice as fast as normal
      # (Conjured is a property; e.g. "Conjured Aged Brie", "Conjured Backstage...")
      # ---------------------------------------------------------------------------

      describe 'Conjured items' do
        context 'conjured normal item' do
          let(:conjured_normal_item) { build_item(name: 'Conjured normal item', sell_in: 5, quality: 10) }

          include_examples 'quality decreases by 2', item: :conjured_normal_item
        end

        context 'conjured normal item after sell-by' do
          let(:conjured_normal_item) { build_item(name: 'Conjured normal item', sell_in: 0, quality: 10) }

          include_examples 'quality decreases by 4', item: :conjured_normal_item
        end

        context 'conjured aged brie' do
          let(:aged_brie) { build_item(name: 'Conjured Aged Brie', sell_in: 5, quality: 10) }

          include_examples 'quality increases by 1', item: :aged_brie
        end

        context 'conjured aged brie with dash separator' do
          let(:aged_brie) { build_item(name: 'Conjured-Aged Brie', sell_in: 5, quality: 10) }

          include_examples 'quality increases by 1', item: :aged_brie
        end

        context 'conjured aged brie with underscore separator' do
          let(:aged_brie) { build_item(name: 'Conjured_Aged Brie', sell_in: 5, quality: 10) }

          include_examples 'quality increases by 1', item: :aged_brie
        end

        context 'conjured aged brie with mixed separators' do
          let(:aged_brie) { build_item(name: 'Conjured - Aged Brie', sell_in: 5, quality: 10) }

          include_examples 'quality increases by 1', item: :aged_brie
        end

        context 'conjured aged brie with no separator' do
          let(:aged_brie) { build_item(name: 'ConjuredAged Brie', sell_in: 5, quality: 10) }

          include_examples 'quality increases by 1', item: :aged_brie
        end

        context 'conjured sulfuras' do
          let(:sulfuras) { build_item(name: 'Conjured Sulfuras, Hand of Ragnaros', sell_in: 0, quality: 80) }

          include_examples 'quality remains unchanged', item: :sulfuras
        end

        context 'conjured backstage pass' do
          # it behaves exactly the same as a normal backstage pass at the moment
          include_examples 'backstage pass quality behaviour', item_name: 'Conjured Backstage passes to a TAFKAL80ETC concert'
        end
      end
    end
  end
end

RSpec.describe ItemUpdater do
  def build_item(name:, sell_in:, quality:)
    Item.new(name, sell_in, quality)
  end

  describe ItemUpdater::Base do
    # Isolate Base behaviour so tests aren't affected by any particular concrete updater's implementation details.
    subject(:base_updater) { Module.new { extend ItemUpdater::Base } }

    describe '#conjured?' do
      it 'returns true when name starts with "Conjured "' do
        expect(base_updater.conjured?(build_item(name: 'Conjured Aged Brie', sell_in: 5, quality: 10))).to be true
      end

      it 'is case-insensitive' do
        expect(base_updater.conjured?(build_item(name: 'CONJURED item', sell_in: 5, quality: 10))).to be true
      end

      it 'returns true with a dash separator' do
        expect(base_updater.conjured?(build_item(name: 'Conjured-Aged Brie', sell_in: 5, quality: 10))).to be true
      end

      it 'returns true with an underscore separator' do
        expect(base_updater.conjured?(build_item(name: 'Conjured_Aged Brie', sell_in: 5, quality: 10))).to be true
      end

      it 'returns true with mixed separators' do
        expect(base_updater.conjured?(build_item(name: 'Conjured - Aged Brie', sell_in: 5, quality: 10))).to be true
      end

      it 'returns false when name does not start with "Conjured "' do
        expect(base_updater.conjured?(build_item(name: 'Aged Brie', sell_in: 5, quality: 10))).to be false
      end

      it 'returns false when "Conjured" appears elsewhere in the name' do
        expect(base_updater.conjured?(build_item(name: 'Not Conjured', sell_in: 5, quality: 10))).to be false
      end

      it 'returns true when there is no separator after "Conjured"' do
        expect(base_updater.conjured?(build_item(name: 'ConjuredAged Brie', sell_in: 5, quality: 10))).to be true
      end
    end

    describe '#update_quality' do
      it 'raises NotImplementedError' do
        expect { base_updater.update_quality(build_item(name: 'item', sell_in: 5, quality: 10)) }
          .to raise_error(NotImplementedError)
      end
    end
  end

  # ---------------------------------------------------------------------------
  # ItemUpdater implementations – verify each extends Base and implements update_quality
  # ---------------------------------------------------------------------------

  shared_examples 'an ItemUpdater implementation' do
    it 'extends ItemUpdater::Base' do
      expect(described_class).to be_a(ItemUpdater::Base)
    end

    it 'implements update_quality without raising an error' do
      expect { described_class.update_quality(build_item(name: 'item', sell_in: 5, quality: 10)) }
        .not_to raise_error
    end
  end

  describe ItemUpdater::Standard do
    include_examples 'an ItemUpdater implementation'
  end

  describe ItemUpdater::Legendary do
    include_examples 'an ItemUpdater implementation'
  end

  describe ItemUpdater::AgedBrie do
    include_examples 'an ItemUpdater implementation'
  end

  describe ItemUpdater::BackstagePass do
    include_examples 'an ItemUpdater implementation'
  end
end