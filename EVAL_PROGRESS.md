# Academic Search Skill 测评进展

> 最后更新: 2026-05-14 13:26

## 目标

复现 ScholarGym、PaSa、AutoResearchBench 等学术搜索 benchmark，使用 GLM-5.1 API 评估 `academic-search` skill 对学术搜索能力的影响。

核心 A/B 口径：

- `no_skill`: 不注入 `academic-search` workflow，使用 benchmark 原始 agent/prompt。
- `with_skill`: 注入 `academic-search` workflow，强调多轮 query 改写、前驱/后续工作表达、严格相关性筛选、arXiv ID/链接验证意识。

## 数据库分析

### 五个 Benchmark 时间线与关系

| 数据库 | 发布时间 | 规模 | 特点 | 状态 |
|--------|----------|------|------|------|
| **LitSearch** | 2024.07 (EMNLP) | 597 queries, 64K corpus | 首个静态科学文献检索 benchmark | query 未下载 |
| **PaSa** | 2025.01 (ACL) | 33,551 train + 1,000 dev + 1,000 test + 50 RealScholar | Paper Search Agent，Crawler + Selector + citation expansion | **完整下载，官方代码已接入 GLM adapter** |
| **ScholarGym** | 2026.01 (ICML) | 2536 queries, 570K corpus | ✅ 整合 PaSa+LitSearch，静态环境 | **完整下载，官方 workflow launcher 已跑 A/B** |
| **Sage** | 2026.02 | 1200 queries, 200K corpus | 跨学科 (CS/Healthcare/Humanities) | Open-Ended 不完整 |
| **AutoResearchBench** | 2026.04 | 1000 queries (600 deep + 400 wide) | 谜语式深度搜索，最难 (~9% SOTA) | 数据完整，官方 runner 已接入；DeepXiv API 未拿到 |

### Benchmark 选择判断

按“能体现 `academic-search` skill 提升”的匹配度：

1. **PaSa 原版**：最贴近 skill。原论文就是 Crawler + Selector + search + citation expansion，和 skill 的多轮改写/引用扩展/筛选同构。
2. **ScholarGym**：最可复现。它整合 PaSa + LitSearch，在静态 570K corpus 上复刻 deep research workflow。
3. **Sage**：适合泛化补充，尤其 open-ended related-work；但当前完整 corpus/retriever 环境尚未搭。
4. **AutoResearchBench**：hard mode，测全文线索和深搜；但官方 DeepXiv API 未公开，当前只能 websearch fallback，不应作为主结果。

## 测评环境搭建进度

### 已完成

- [x] 下载 ScholarGym 完整数据集 (scholargym_bench.jsonl + scholargym_paper_db.json)
- [x] 创建测评目录结构 `eval/scholargym/`
- [x] 配置 GLM-5.1 API 接口 (`api.py`)
- [x] 构建 BM25 索引 (570K 文档, 747MB)
- [x] 创建 ScholarGym 官方代码复用 launcher (`eval/scholargym/run_eval.py`)
- [x] 配置 `.env` 文件模板
- [x] **添加 4 并发支持** (`--workers 4`)
- [x] **创建 AutoResearchBench 评估环境** (`eval/autoresearchbench/`)
- [x] 下载 PaSa gated 数据集到 `data/raw/pasa-full/`
- [x] 克隆 PaSa 官方代码到 `data/raw/pasa-code/`
- [x] 创建 PaSa 静态 title baseline (`eval/pasa/run_eval.py`)
- [x] 创建 PaSa 官方框架 + GLM adapter (`eval/pasa/run_official_glm.py`)
- [x] 为 PaSa 官方框架添加 SerpAPI backend monkeypatch（最小改动，不改官方 `utils.py`）
- [x] 创建 PaSa 环境配置文档 (`eval/pasa/ENV_SETUP.md`)
- [x] 创建 AutoResearchBench 官方代码 launcher (`eval/autoresearchbench/run_official.py`)

### 进行中

- [x] ScholarGym 10 条快速测试 (Recall 0.0750, Precision 0.0643, F1 0.0682)
- [x] ScholarGym 10 条 `with_skill` 原 pipeline 测试 (Recall 0.0750, Precision 0.0667, F1 0.0583)
- [x] AutoResearchBench 3 条快速测试 (Accuracy 0.00%, 0/3)
- [x] ScholarGym 官方 launcher smoke：2 条 no_skill 跑通，能走官方 workflow、BM25 shim、逐 query 落盘
- [x] PaSa 静态 title baseline smoke：RealScholar 2 条跑通
- [x] PaSa 官方框架 GLM adapter import smoke：通过
- [x] AutoResearchBench 官方 websearch fallback smoke：能导入、能落盘
- [ ] ScholarGym 官方 A/B 50 条评估正在跑：
  - `no_skill`: `eval/scholargym/results/scholargym_ab_1000_no_skill/results.jsonl`
  - `with_skill`: `eval/scholargym/results/scholargym_ab_1000_with_skill/results.jsonl`
  - 当前进度（2026-05-14 13:26 左右）：`no_skill` 约 4/50，`with_skill` 约 5/50
- [ ] PaSa 官方框架 smoke：GLM 正常、官方 workflow 正常，但当前 SerpAPI key 在本机直连返回 `401 Unauthorized`
- [ ] AutoResearchBench DeepXiv 官方环境：缺 `PAPER_SEARCH_API_URL`

### 当前速度和问题观察

- ScholarGym 官方 full pipeline 很慢：每条 query 会触发 5 轮 planner + 多个 selector LLM 调用。两组各 `--workers 2` 时，Real-world 速度约为小时级完成数条。
- ScholarGym 曾因 `Network is unreachable` 崩溃；已在 launcher 内加单 query 重试：
  - `--query-retries 6`
  - `--retry-sleep 60`
- ScholarGym 结果是单条 query 完成后写 `results.jsonl`；`summary.json` 只有每 `--save-every 10` 条才写。
- PaSa 官方框架更贴合 skill，但依赖 Google search backend。PaSa 原代码默认 Serper.dev；已在 adapter 中支持 SerpAPI.com，但当前提供的 key 在本机直连 SerpAPI 返回 401，可能需要公司内网/集群代理或正确 key。
- Serper 免费额度 2500 query 理论上足够先跑 PaSa RealScholar A/B：50 条 × 5 search queries × 2 conditions ≈ 500 search requests。

## 目录结构

```
academic-search-eval/
├── README.md
├── EVAL_PROGRESS.md
├── requirements.txt
├── setup_data.sh              # 从 GitHub Release 下载数据
├── .gitignore
│
├── skill/                     # academic-search skill (A/B 核心变量)
│   ├── SKILL.md
│   ├── paper-download-classify.md
│   ├── write-related-work.md
│   └── write-survey-review.md
│
├── eval/
│   ├── scholargym/            # ScholarGym 评估 (570K corpus)
│   │   ├── run_eval.py        # 官方 workflow launcher
│   │   ├── api.py             # GLM-5.1 API 封装
│   │   ├── config.py
│   │   ├── build_bm25_index.py
│   │   └── .env.example
│   ├── pasa/                  # PaSa 评估
│   │   ├── run_eval.py
│   │   ├── run_official_glm.py
│   │   ├── config.py
│   │   ├── build_bm25_index.py
│   │   └── ENV_SETUP.md
│   └── autoresearchbench/     # AutoResearchBench 评估
│       ├── run_eval.py
│       ├── run_official.py
│       └── config.py
│
├── data/                      # .gitignore，通过 setup_data.sh 下载
│   ├── scholargym/            # scholargym_bench.jsonl + scholargym_paper_db.json
│   ├── scholargym-code/       # ScholarGym 官方代码
│   ├── pasa/                  # PaSa 完整数据集
│   ├── pasa-code/             # PaSa 官方代码
│   ├── autoresearchbench/     # AutoResearchBench.jsonl
│   └── autoresearchbench-code/
│
└── results/                   # .gitignore
```

## 使用方法

### ScholarGym

```bash
# 测试 API 连接
python3 eval/scholargym/run_eval.py --test-api

# 官方 workflow smoke
python3 eval/scholargym/run_eval.py --smoke-test --condition no_skill --output eval/scholargym/results/smoke_official_no_skill

# 当前 50 条 A/B 跑法：两组各 workers=2，总并发 4
nohup python3 eval/scholargym/run_eval.py --subset all --max-queries 50 --condition no_skill --workers 2 --save-every 10 --resume --query-retries 6 --retry-sleep 60 --output eval/scholargym/results/scholargym_ab_1000_no_skill >> eval/scholargym/logs/scholargym_ab_1000_no_skill.nohup.log 2>&1 &
nohup python3 eval/scholargym/run_eval.py --subset all --max-queries 50 --condition with_skill --workers 2 --save-every 10 --resume --query-retries 6 --retry-sleep 60 --output eval/scholargym/results/scholargym_ab_1000_with_skill >> eval/scholargym/logs/scholargym_ab_1000_with_skill.nohup.log 2>&1 &
```

### PaSa

```bash
# 静态 title baseline 索引
python3 eval/pasa/build_bm25_index.py

# 静态 title baseline smoke
python3 eval/pasa/run_eval.py --dataset realscholar_test --condition no_skill --selection-mode retrieval --max-queries 2 --workers 1 --save-every 1 --output eval/pasa/results/smoke_realscholar_no_skill_retrieval

# 官方 PaSa framework + GLM adapter smoke
# 需要可用的 Serper.dev 或 SerpAPI.com key
python3 eval/pasa/run_official_glm.py \
  --dataset realscholar_test \
  --condition no_skill \
  --max-queries 1 \
  --expand-layers 1 \
  --search-queries 3 \
  --search-papers 5 \
  --expand-papers 5 \
  --threads-num 5 \
  --output eval/pasa/results/pasa_official_smoke_no_skill
```

### AutoResearchBench

```bash
# 官方环境变量检查（DeepXiv 需要 PAPER_SEARCH_API_URL）
python3 eval/autoresearchbench/run_official.py --check-env --search-tool deepxiv

# websearch fallback smoke
python3 eval/autoresearchbench/run_official.py --smoke-test --task deep --search-tool websearch --output-dir eval/autoresearchbench/results/smoke_official_websearch

# 旧版 LLM-only baseline
python3 eval/autoresearchbench/run_eval.py --max-queries 10
```

## 时间估算

粗略估算（实际受 API 速度、网络、外部搜索影响很大）：

| 测试集 | 条数 | 单线程 | 4 并发 |
|--------|------|--------|--------|
| ScholarGym 官方 full workflow | 50 | 很慢 | **一天级别** |
| PaSa RealScholar 官方框架 | 50 | 取决于 Google/arXiv/ar5iv | 建议先 smoke |
| PaSa title static baseline | 50 | 较快 | 小时内 |
| AutoResearchBench DeepXiv | 600 | 取决于 DeepXiv API | 未能测 |

## 评估指标

| 指标 | 说明 |
|------|------|
| **Recall** | 选中论文中 ground-truth 的覆盖率 |
| **Precision** | 选中论文中 ground-truth 的准确率 |
| **F1** | Recall 和 Precision 的调和平均 |
| **Ret.Recall** | 检索阶段的 Recall（BM25 直接检索） |
| **Avg.Distance** | Query Planning 质量指标 |

PaSa 官方 `metrics.py` 还会报告：

| 指标 | 说明 |
|------|------|
| **crawler recall** | Crawler 所触达论文集合对答案集合的覆盖 |
| **precision** | Selector 选中论文准确率 |
| **recall** | Selector 选中论文召回率 |
| **recall@20/50/100** | 按 crawler score 排序后 top-k 召回 |

## 当前阻塞点

1. **PaSa 官方开放搜索**：需要可用的 Google SERP provider。
   - Serper.dev 免费额度 2500 query，足够先跑 RealScholar A/B。
   - SerpAPI.com adapter 已写好，但当前提供的 key 在本机直连返回 `401 Unauthorized`。
   - 如果公司 key 只能在内部集群 + proxy 使用，需要把 repo 迁到公司集群跑。
2. **AutoResearchBench DeepXiv**：需要 `PAPER_SEARCH_API_URL`，HF token 只能下载数据，不能提供 DeepXiv retrieval service。
3. **仓库迁移**：
   - 代码可以上 GitHub/private repo。
   - 不要提交 `.env` / API key / token。
   - 大数据（PaSa 2.67GB、ScholarGym 570K corpus）不建议走 GitHub；若公司下载繁琐，可考虑 Git LFS / Release / 内部对象存储，但要注意 license 和 repo 体积。
   - 仓库名建议改成 `academic-search-skill-eval` 或 `literature-search-skill-benchmark`，不要继续叫 `claude-code-main`。

## 参考

- [ScholarGym Paper](https://arxiv.org/abs/2601.21654)
- [ScholarGym GitHub](https://github.com/shenhao-stu/ScholarGym)
- [PaSa Paper](https://arxiv.org/abs/2501.10120)
- [PaSa GitHub](https://github.com/bytedance/pasa)
- [AutoResearchBench GitHub](https://github.com/CherYou/AutoResearchBench)
- [GLM API 文档](https://open.bigmodel.cn/dev/api)

## 下一步计划

1. 等 ScholarGym 50 条 A/B 到 10 条后看第一版 summary。
2. 确认可用 Serper.dev 或 SerpAPI.com key，跑 PaSa 官方框架 1 条 smoke。
3. 若 PaSa smoke 成功，先跑 RealScholar 50 条 A/B。
4. 设计迁移到公司集群的 repo/package 结构和 job 脚本，避免本机 proxy/key 限制。
5. AutoResearchBench 等拿到 DeepXiv API 后再跑官方 deep/wide。
