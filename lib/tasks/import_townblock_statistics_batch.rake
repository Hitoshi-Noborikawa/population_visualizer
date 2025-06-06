require 'csv'

namespace :import do
  desc "all_townblocks.csv から Townblock（町丁・字）マスタを一括生成して登録する（insert_all 版）"
  task from_statistics_batch: :environment do
    puts "=== Townblock Master Import from all_townblocks.csv (batch) 開始 ==="

    # 1) CSV ファイルパス
    csv_path = Rails.root.join("db/seeds/statistics/merged/all_townblocks.csv")

    # 2) ファイル全体を文字列として読み込み（文字コードは実際のファイルに合わせて 'cp932' など）
    raw_text = File.read(csv_path, encoding: 'cp932')

    # 3) 改行コードを統一（"\r\n" や "\r" を "\n" に置換）
    normalized_text = raw_text.gsub(/\r\n?/, "\n")
    lines = normalized_text.split("\n")

    # 4) ヘッダー行を探す（「市区町村コード」を含む行）
    header_index = lines.find_index { |l| l.include?("市区町村コード") }
    unless header_index
      puts "ERROR: CSV 内に「市区町村コード」を含む行が見つかりませんでした。"
      exit 1
    end

    # 5) ヘッダー行とデータ行を分離し、「行番号＋カンマ」を取り除く
    raw_header_line = lines[header_index]
    data_lines = lines[(header_index + 1)..-1] || []

    # 「^数字+,」を削除
    trimmed_header = raw_header_line.sub(/\A\d+,/, "")
    trimmed_data_lines = data_lines.map { |l| l.sub(/\A\d+,/, "") }

    # 6) まとめて CSV.parse（headers: true）
    csv_content = ([trimmed_header] + trimmed_data_lines).join("\n")
    csv_table   = CSV.parse(csv_content, headers: true)

    # 7) 必要な列名を実ファイルの見出しと完全一致させる
    city_code_col       = "市区町村コード"
    unit_code_col       = "基本単位区番号"
    town_name_col       = "大字・町名"
    small_area_name_col = "字・丁目名"

    # 8) すでに DB に存在する Townblock.code を先に全部取得しておく
    existing_codes = Townblock.pluck(:code).to_set
    puts "→ 既存 Townblock コード数: #{existing_codes.size}"

    # 9) 挿入用の配列を用意（INSERT_BATCH_SIZEずつバルク挿入する）
    insert_batch = []
    INSERT_BATCH_SIZE = 20_000  # 一度にバルク登録する件数。メモリと DB 負荷に合わせて調整してください。

    # 10) CSV の各行をループして「新規レコードだけ」を insert_batch に追加
    csv_table.each do |row|
      # (A) 市区町村コードを5桁にゼロ埋め
      city_code = row[city_code_col].to_s.strip.rjust(5, "0")
      next if city_code.blank?

      # (B) 基本単位区番号を4桁にゼロ埋め
      unit_code = row[unit_code_col].to_s.strip.rjust(4, "0")
      next if unit_code.blank?

      # (C) JIS9桁コードを生成
      jis9 = "#{city_code}#{unit_code}"
      # すでに存在していればスキップ
      next if existing_codes.include?(jis9)

      # (D) 町丁・字名を作成
      name1 = row[town_name_col].to_s.strip
      name2 = row[small_area_name_col].to_s.strip
      full_name = if name1.empty?
                    name2
                  elsif name2.empty?
                    name1
                  else
                    "#{name1}#{name2}"
                  end
      next if full_name.blank?

      # (E) City をコードで検索
      city = City.find_by(code: city_code)
      unless city
        # まだ City マスタにない行はスキップ or ログに残す
        next
      end

      # (F) 挿入用ハッシュを準備（insert_all 用）
      now = Time.current
      insert_batch << {
        code:       jis9,
        name:       full_name,
        city_id:    city.id,
        created_at: now,
        updated_at: now
      }
      existing_codes.add(jis9)  # いま追加したコードは「既存」に含めておく

      # (G) 一定数たまったらバルクインサート
      if insert_batch.size >= INSERT_BATCH_SIZE
        Townblock.insert_all(insert_batch)
        puts "  →  #{insert_batch.size} 件をバルクインサート完了 (累計登録済み: #{existing_codes.size} 件)"
        insert_batch.clear
      end
    end

    # 11) 残バッファを最後に登録
    if insert_batch.any?
      Townblock.insert_all(insert_batch)
      puts "  →  残り #{insert_batch.size} 件をバルクインサート完了 (累計登録済み: #{existing_codes.size} 件)"
      insert_batch.clear
    end

    puts "=== Townblock Master Import (batch) 完了 ==="
  end
end
