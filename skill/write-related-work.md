# Write Related Work

基于已有论文集合生成 Related Work 初稿。这个流程只处理写作组织，不重新找论文，也不负责下载 PDF。

理论参考：需要处理长篇综述、survey 或 review 类型选择时，再参考 [write-survey-review.md](write-survey-review.md)；普通 related work 不要展开成写作理论说明。

## Workflow

### Step 1 — 判断用户是否已有研究想法

先判断用户是否已经给出自己的研究想法，例如 thesis、方法草图、实验计划、要批判的对象、目标 venue 或 seminar 主题。

| 情况 | 写法 |
|---|---|
| 用户已有研究想法 | 围绕用户想法写，把已有论文组织成“为什么需要这项工作”的论证链 |
| 用户只有主题方向 | 先发散组织 2-3 个可能 framing，再选择最自然的一种写初稿 |
| 用户只给论文集合 | 写 exploratory related work，并明确标注“可能的研究切入点” |

开始写正文前尽量明确：

- 本文研究问题是什么
- 本文方法或观点和已有工作的差异是什么
- 初稿面向论文、proposal、seminar 还是普通报告

如果缺少关键信息，只问最少问题；能从用户上下文推断的不要重复问。

### Step 2 — 确定输出位置

不要把初稿写进 skill 所在目录。默认写到项目根目录：

```text
research/<topic-slug>/drafts/related-work.md
```

如果用户指定了输出目录或已有草稿文件，以用户指定位置为准。

### Step 3 — 读取已有论文集合

优先使用：

1. `research/<topic-slug>/papers/metadata.md`
2. `SKILL.md` 生成的论文主表
3. 用户指定的 PDF、笔记或草稿

读取时建立内部映射，但默认不完整暴露在正文里：

| 字段 | 含义 |
|---|---|
| paper_role | `foundation` / `method` / `benchmark` / `critique` / `closest-work` / `survey` |
| citation_intent | `background` / `method-use` / `comparison` / `limitation` / `support` |
| relation_to_user_idea | `supports` / `contrasts` / `extends` / `exposes-gap` / `competes` |

无法判断时标 `neutral`，不要强行解释引用功能。

### Step 4 — 组织叙事线

不要按论文逐篇堆砌。先把论文压成 3-5 条 thematic lines，每条线内部用轻量 CARS 检查：

1. **Territory**：这组工作已经建立了什么共识、能力或评测范式？
2. **Niche**：它们留下了什么具体缺口、争议、限制或未解释现象？
3. **Positioning**：这条线如何连接到用户的研究想法？

Move 3 不必每段都写；但关键叙事线结尾必须把已有工作自然转到用户问题。更稳的写法是“已有工作证明 A，但在 B 条件下仍不清楚”，不要轻易写“没人做过”。

### Step 5 — 生成初稿

先内部生成 paragraph plan，再写自然正文。paragraph plan 至少包含：

| 字段 | 含义 |
|---|---|
| topic | 段落主题句 |
| claim | 这段要证明的主张 |
| citations | 支撑论文 |
| bridge | 这段如何服务用户研究想法 |

最终输出默认：

1. Related Work 正文初稿
2. 简短 paragraph-citation mapping
3. 需要用户补充的本文方法细节
4. claim-citation audit：只列强 claim、综合性 claim 和证据不足 claim

## Writing Rules

- 不要编造引用。
- 不要把“相关”写成“解决了同一个问题”，除非论文确实如此。
- 每段必须有清晰主题句。
- 优先写研究脉络，不写论文流水账。
- 不确定的论断标 `[需要核验]`。
- 如果用户已有目标 venue 或写作风格，优先贴近目标风格。
- 不要把 draft 写在 skill 文档旁边。
- 不要为了展示 workflow 牺牲正文流畅度；workflow 产物服务检查，正文要像正常论文段落。
