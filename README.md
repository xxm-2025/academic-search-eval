# Academic Search Skill 评测

评估 Cursor `academic-search` skill 对学术文献搜索能力的提升效果。

## A/B 测试设计

| 条件 | 说明 |
|------|------|
| `no_skill` | 不注入 skill，使用 benchmark 原始 agent/prompt |
| `with_skill` | 注入 `academic-search` workflow，包含多轮 query 改写、引用扩展、严格筛选 |

## Benchmark

| 名称 | 规模 | 特点 |
|------|------|------|
| **ScholarGym** (ICML 2026) | 2536 queries, 570K corpus | 整合 PaSa+LitSearch，静态环境，可复现性最好 |
| **PaSa** (ACL 2025) | 33K train + 1K test + 50 RealScholar | Paper Search Agent，Crawler+Selector+citation expansion |
| **AutoResearchBench** (2026) | 1000 queries (600 deep + 400 wide) | 谜语式深度搜索，最难 (~9% SOTA) |

## 快速开始

### 1. 安装依赖

```bash
pip install -r requirements.txt
```

### 2. 下载数据

```bash
# 从 GitHub Release 下载全部评测数据
bash setup_data.sh

# 或只下载需要的部分
bash setup_data.sh scholargym
bash setup_data.sh pasa
```

### 3. 构建索引

```bash
# ScholarGym BM25 索引（约 747MB，需要几分钟）
python3 eval/scholargym/build_bm25_index.py
```

### 4. 配置 API

```bash
cp eval/scholargym/.env.example eval/scholargym/.env
# 编辑 .env 填入你的 API key
```

### 5. 运行评测

```bash
# 测试 API 连接
python3 eval/scholargym/run_eval.py --test-api

# Smoke test (2 条)
python3 eval/scholargym/run_eval.py \
  --smoke-test --condition no_skill \
  --output eval/scholargym/results/smoke_no_skill

# A/B 正式评测 (50 条, 2 并发)
nohup python3 eval/scholargym/run_eval.py \
  --subset all --max-queries 50 --condition no_skill \
  --workers 2 --save-every 10 --resume \
  --query-retries 6 --retry-sleep 60 \
  --output results/scholargym_ab_no_skill \
  >> logs/scholargym_no_skill.log 2>&1 &

nohup python3 eval/scholargym/run_eval.py \
  --subset all --max-queries 50 --condition with_skill \
  --workers 2 --save-every 10 --resume \
  --query-retries 6 --retry-sleep 60 \
  --output results/scholargym_ab_with_skill \
  >> logs/scholargym_with_skill.log 2>&1 &
```

## 目录结构

```
academic-search-eval/
├── README.md
├── EVAL_PROGRESS.md          # 详细进展记录
├── requirements.txt
├── setup_data.sh             # 数据下载脚本
├── .gitignore
│
├── skill/                    # academic-search skill (A/B 测试核心变量)
│   ├── SKILL.md
│   ├── paper-download-classify.md
│   ├── write-related-work.md
│   └── write-survey-review.md
│
├── eval/                     # 评估代码
│   ├── scholargym/           # ScholarGym (主评测)
│   │   ├── run_eval.py       # 官方 workflow launcher
│   │   ├── api.py            # GLM-5.1 API 封装
│   │   ├── config.py
│   │   ├── build_bm25_index.py
│   │   └── .env.example
│   ├── pasa/                 # PaSa (补充评测)
│   │   ├── run_eval.py
│   │   ├── run_official_glm.py
│   │   ├── config.py
│   │   ├── build_bm25_index.py
│   │   └── ENV_SETUP.md
│   └── autoresearchbench/    # AutoResearchBench (hard mode)
│       ├── run_eval.py
│       ├── run_official.py
│       └── config.py
│
├── data/                     # 评测数据 (.gitignore, 通过 setup_data.sh 下载)
│   ├── scholargym/           # scholargym_bench.jsonl + scholargym_paper_db.json
│   ├── scholargym-code/      # ScholarGym 官方代码
│   ├── pasa/                 # PaSa 完整数据集
│   ├── pasa-code/            # PaSa 官方代码
│   ├── autoresearchbench/    # AutoResearchBench.jsonl
│   └── autoresearchbench-code/
│
└── results/                  # 评测结果 (.gitignore)
```

## 评估指标

| 指标 | 说明 |
|------|------|
| **Recall** | 选中论文中 ground-truth 的覆盖率 |
| **Precision** | 选中论文中 ground-truth 的准确率 |
| **F1** | Recall 和 Precision 的调和平均 |

## 数据来源

- [ScholarGym](https://github.com/shenhao-stu/ScholarGym) (ICML 2026)
- [PaSa](https://github.com/bytedance/pasa) (ACL 2025)
- [AutoResearchBench](https://github.com/CherYou/AutoResearchBench)
- [GLM API](https://open.bigmodel.cn/dev/api)
