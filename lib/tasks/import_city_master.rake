require 'csv'

namespace :import do
  desc "市区町村マスタ CSV を一括インポートする"
  task city_master: :environment do
    puts "=== City Master Import 開始 ==="

    # ① CSV ファイルのパス（1つだけ、または if 複数ファイルなら Dir.glob でループさせる）
    csv_path = Rails.root.join("db/seeds/statistics/FEA_hyoujun-20250605232526.csv")

    # ② 文字コードに注意：Shift_JIS(CP932) であれば encoding: 'cp932' などを指定
    CSV.foreach(csv_path, headers: true, encoding: 'utf-8') do |row|
      # カラム名は見出し行の日本語をそのまま使います
      # row["標準地域コード"], row["都道府県"], row["政令市･郡･支庁･振興局等"], row["市区町村"]

      # --- (A) 都道府県の取得 ---
      #    Prefecture は seeds.rb などで事前に登録しておく必要があります
      pref_name = row["都道府県"].to_s.strip
      prefecture = Prefecture.find_by(name: pref_name)
      unless prefecture
        puts "  [Skip] Prefecture not found: #{pref_name}"
        next
      end

      # --- (B) City コード (string) を 5桁ゼロ埋めで整形 ---
      #    CSV の「標準地域コード」は先頭ゼロが落ちて例: 1101 のようになっているため、
      #    5 桁にゼロ埋めして "01101" 形式にする。
      raw_code = row["標準地域コード"].to_s.strip
      city_code = raw_code.rjust(5, "0")  # 例: "01101"

      # --- (C) City 名を組み立てる ---
      #    「市区町村」列が空なら「政令市･郡･…」のみ、それ以外は両方を結合。
      core_name = row["政令市･郡･支庁･振興局等"].to_s.strip  # 例: "札幌市"
      ward_name = row["市区町村"].to_s.strip                  # 例: "中央区" or ""

      city_name = if ward_name.empty?
                    core_name
                  else
                    "#{core_name}#{ward_name}"
                  end

      # --- (D) 不要であれば重複チェックと登録 ---
      city = City.find_or_initialize_by(code: city_code)
      city.name         = city_name
      city.prefecture   = prefecture

      if city.save
        # 登録成功 or 既存で問題なし
      else
        puts "  [Error] City save failed: code=#{city_code}, name=#{city_name}, errors=#{city.errors.full_messages.join(', ')}"
      end
    end

    puts "=== City Master Import 完了 ==="
  end
end
