require 'csv'

namespace :import do
  desc "全国の町丁・字別（男女別）統計データをバルクインサートする"
  task townblocks: :environment do
    puts "=== TownblockStatistic (男女別) Import 開始 ==="

    # 1) all_townblocks.csv のパス
    csv_path = Rails.root.join('db/seeds/statistics/merged/all_townblocks.csv')

    # 2) ファイルを文字列で読み込み（CP932 前提）
    raw_text = File.read(csv_path, encoding: 'cp932')

    # 3) 改行コードを "\n" に統一
    normalized = raw_text.gsub(/\r\n?/, "\n")
    lines = normalized.split("\n")

    # 4) 「市区町村コード」を含む行を探してヘッダー行とみなす
    header_index = lines.find_index { |l| l.include?('市区町村コード') }
    if header_index.nil?
      puts "ERROR: CSV に「市区町村コード」が見つかりませんでした。"
      exit 1
    end

    raw_header_line = lines[header_index]
    data_lines     = lines[(header_index + 1)..-1] || []

    # 5) 各行の先頭にある「行番号＋カンマ」を取り除く
    trimmed_header     = raw_header_line.sub(/\A\d+,/, '')
    trimmed_data_lines = data_lines.map { |l| l.sub(/\A\d+,/, '') }

    # 6) ヘッダー＋データをまとめてCSV.parse
    csv_content = ([trimmed_header] + trimmed_data_lines).join("\n")
    csv_table   = CSV.parse(csv_content, headers: true)

    # 7) 実際の見出しと完全一致する列名を指定
    city_code_col  = '市区町村コード'
    unit_code_col  = '基本単位区番号'
    total_col      = '総数'
    male_col       = '男'
    female_col     = '女'
    households_col = '-'  # CSV 上の世帯数列が "-" という列見出しになっている

    # 8) 既存 Townblock コードをメモリに読み込む
    existing_tb_codes = Townblock.pluck(:code).to_set
    puts "→ 既存 Townblock コード数: #{existing_tb_codes.size}"

    batch_size = 20_000
    buffer     = []

    csv_table.each_with_index do |row, i|
      # (1) 市区町村コード（5桁にゼロ埋め）
      city_code_raw = row[city_code_col].to_s.strip
      next if city_code_raw.blank?
      city_code = city_code_raw.rjust(5, '0')

      # (2) 基本単位区番号（4桁にゼロ埋め）
      unit_code_raw = row[unit_code_col].to_s.strip
      next if unit_code_raw.blank?
      unit_code = unit_code_raw.rjust(4, '0')

      # (3) JIS9桁コードを組み立て
      tb_code = "#{city_code}#{unit_code}"
      next unless existing_tb_codes.include?(tb_code)

      tb_id = Townblock.find_by(code: tb_code)&.id
      unless tb_id
        Rails.logger.warn "Townblock not found (code=#{tb_code}) at CSV line #{i + 1}"
        next
      end

      # (4) 「総数」「男」「女」「世帯数」を先に変数に入れておく
      total_val = row[total_col].to_s.strip.gsub(',', '').to_i
      male_val = row[male_col].to_s.strip.gsub(',', '').to_i
      female_val = row[female_col].to_s.strip.gsub(',', '').to_i
      household_val = row[households_col].to_s.strip.gsub(',', '').to_i

      # (5) 共通の固定値
      year_val       = 2020
      age_group_val  = '全世代'
      now            = Time.current

      # (6) 「総数」レコードを追加
      if total_val > 0
        buffer << {
          townblock_id: tb_id,
          year:         year_val,
          sex:          'T',
          age_group:    age_group_val,
          population:   total_val,
          households:   household_val,
          created_at:   now,
          updated_at:   now
        }
      end

      # (7) 「男」レコードを追加
      if male_val > 0
        buffer << {
          townblock_id: tb_id,
          year:         year_val,
          sex:          'M',
          age_group:    age_group_val,
          population:   male_val,
          households:   0,
          created_at:   now,
          updated_at:   now
        }
      end

      # (8) 「女」レコードを追加
      if female_val > 0
        buffer << {
          townblock_id: tb_id,
          year:         year_val,
          sex:          'F',
          age_group:    age_group_val,
          population:   female_val,
          households:   0,
          created_at:   now,
          updated_at:   now
        }
      end

      # (9) 今回追加した tb_code は「登録済」セットにも加えておく
      existing_tb_codes.add(tb_code)

      # (10) バッファが一杯になったらバルクインサート
      if buffer.size >= batch_size
        TownblockStatistic.insert_all(buffer)
        puts "  → データを #{buffer.size} 件バルクインサートしました (累計 #{existing_tb_codes.size} 件)"
        buffer.clear
      end
    end

    # (11) 残りのバッファを最後にインサート
    if buffer.any?
      TownblockStatistic.insert_all(buffer)
      puts "  → 残り #{buffer.size} 件をバルクインサートしました (累計 #{existing_tb_codes.size} 件)"
      buffer.clear
    end

    puts "=== TownblockStatistic (男女別) Import 完了 ==="
  end
end
