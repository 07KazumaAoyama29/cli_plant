# lib/cli_plant/cli.rb
require "thor"
require "colorize"
require "json"

module CliPlant
  class CLI < Thor
    # 植物のデータ保存先
    DATA_FILE = File.expand_path("~/.cli_plant_data.json")

    desc "status", "植物の様子を見る"
    def status
      data = load_data
      print_plant(data[:level])
      puts "現在のレベル: #{data[:level]}".green
      puts "水分: #{data[:water]}/10".cyan
    end

    desc "water", "水をやる"
    def water
      data = load_data
      if data[:water] >= 10
        puts "水はもう十分です！根腐れしちゃいます！".red
      else
        data[:water] += 1
        data[:exp] += 10
        
        # 経験値がたまったらレベルアップ
        if data[:exp] >= 100
          data[:level] += 1
          data[:exp] = 0
          puts "🎉 レベルアップしました！植物が大きくなりました！ 🎉".yellow.bold
        else
          puts "水をやりました。植物が喜んでいます！".blue
        end
        
        save_data(data)
      end
    end

    private

    def load_data
      return { level: 1, exp: 0, water: 0 } unless File.exist?(DATA_FILE)
      JSON.parse(File.read(DATA_FILE), symbolize_names: true)
    end

    def save_data(data)
      File.write(DATA_FILE, JSON.generate(data))
    end

    def print_plant(level)
      case level
      when 1
        puts "  🌱  "
      when 2
        puts "  🌿  "
      else
        puts "  🌳  "
      end
    end
  end
end