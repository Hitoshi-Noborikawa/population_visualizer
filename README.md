# README

## N-Gov
https://www.e-stat.go.jp/ の統計データを使ったサンプルアプリ
csvファイルは用意していない...

## ER

``` mermaid
erDiagram
    categories {
        int id PK
        string name
        text description
        datetime created_at
        datetime updated_at
    }
    cities {
        int id PK
        bigint prefecture_id FK
        string code
        string name
        datetime created_at
        datetime updated_at
    }
    comments {
        int id PK
        bigint commentable_id
        string commentable_type
        string name
        string email
        text content
        datetime created_at
        datetime updated_at
    }
    items {
        int id PK "集計項目"
        bigint survey_id FK
        string name
        string data_column "csvの列名"
        int display_order "表示順 不要だな"
        datetime created_at
        datetime updated_at
    }
    prefectures {
        int id PK
        string code
        string name
        datetime created_at
        datetime updated_at
    }
    saved_views {
        int id PK
        string name
        text filters
        datetime created_at
        datetime updated_at
    }
    survey_statistics {
        int id PK "調査項目ごとのランキング"
        bigint survey_id FK
        bigint item_id FK
        bigint townblock_statistic_id FK
        int rank
        datetime created_at
        datetime updated_at
    }
    survey_tags {
        int id PK
        bigint survey_id FK
        bigint tag_id FK
        datetime created_at
        datetime updated_at
    }
    surveys {
        int id PK "調査結果"
        bigint category_id FK
        string title
        text description
        boolean active
        datetime created_at
        datetime updated_at
    }
    tags {
        int id PK
        string name
        datetime created_at
        datetime updated_at
    }
    townblock_statistics {
        int id PK "各街区ごとの人口、世帯数、面積、建物数"
        bigint townblock_id FK
        int year
        string sex
        string age_group
        int population "人口"
        int households "居住地"
        datetime created_at
        datetime updated_at
    }
    townblocks {
        int id PK "街区 「○丁目△番」の△番"
        bigint city_id FK
        string code
        string name
        datetime created_at
        datetime updated_at
    }

    prefectures ||--o{ cities                : has
    cities      ||--o{ townblocks            : has
    townblocks  ||--o{ townblock_statistics  : has
    surveys     ||--o{ items                 : has
    surveys     ||--o{ survey_statistics     : has
    items       ||--o{ survey_statistics     : has
    townblock_statistics ||--o{ survey_statistics : has
    surveys     ||--o{ survey_tags           : has
    tags        ||--o{ survey_tags           : has
    categories  ||--o{ surveys               : has

```
