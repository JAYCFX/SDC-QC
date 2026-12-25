---
name: SDC Quality Check
description: 检查与加固 Synopsys 时序约束（SDC）质量。用于把多文件、变量化、proc 化的约束脚本（.tcl/.sdc）求值展开成扁平、可直接 source 的 SDC，并校验周期/余量/uncertainty/IO delay 等数值正确性与已知 bug 模式。当用户问 SDC 里某个数值怎么算出来的、某个变量没 set 会怎样、约束缺文件、或要求生成可交付扁平 SDC 时使用。
metadata:
  opencode/autoinvoke: true
---

# SDC Quality Check

把约束脚本**真正执行一遍**（tclsh + 工具命令 stub），让每个变量/表达式/proc
都变成最终数值，然后做数值与语义校验。原始约束文件一字节不改。

## 输入输出约定（先读这个）

| 项 | 放哪 | 说明 |
|----|------|------|
| **待检查约束**（.tcl/.sdc，可多文件+变量+proc） | **你自己的约束工程目录**，如 `~/proj_xxx/constraints/` | 只需知道入口文件路径；**不要**拷进本 skill 仓库。`-entry` 指向它 |
| **profile** `myproj.profile.tcl` | 与约束工程放一起（同目录或同级 `qc/`） | 含该项目专属的 flow 输入/corner/层级/LUT 路径，改动只在项目内 |
| **产物** `*.evaluated.sdc` | 默认 entry 同目录；建议 `-out <proj>/qc/<name>.evaluated.sdc` | 扁平可 source SDC + QC 注解 |
| **QC 报告** | 缺省屏幕输出；`--json` 拿结构化结果 | 不落盘也可 `tee` 到 `qc/` |
| **本仓库 `examples/lut/`** | 只读参考 | 加载真实 LUT 的路径源，见 profile 段 |

典型目录形态：

```
~/proj_xxx/constraints/
├── top.func.tcl              # ← 待检查入口（-entry）
├── top.func.clock.tcl        #   source 链里的兄弟文件
├── myproj.profile.tcl        # ← 项目专属 profile（-profile）
└── qc/
    └── top.func.evaluated.sdc # ← 产物（-out），建议每次进 qc/ 存档
```

**铁律**：待检查件永远放你自己的项目里，`-entry` 指过去即可。本 skill 仓库
（SDC-QC）只含工具代码与参考实现，不含任何项目的私有数据——这样升级工具、
换项目、共享仓库都不会牵动你的原始约束。

## 命令速查

```bash
S=SDC-QC/.opencode/skills/sdc-qc/scripts

# 【推荐】一键标准化：展开 + 校验 + 打包成单个报告文件
bash $S/sdc_qc_run.sh -entry <entry.tcl> -profile <p.tcl> [-outdir DIR] \
                      [-design top] [-var NAME=VALUE]... [-strict]
#   产物固定命名：
#     <outdir>/<stem>.evaluated.sdc   扁平可 source SDC
#     <outdir>/<stem>.qc.md           标准化 QC 报告（意见+结果一个文件）
#   <outdir> 默认 <entry 目录>/qc
#   exit 0 = PASS, 1 = FAIL

# 分步执行
tclsh $S/sdc_eval_expand.tcl -entry <entry.tcl> \
      [-out file.sdc] [-profile p.tcl] [-var NAME=VALUE]... [-design top]
#   -profile:  flow 输入(OPT_STAGE/corner/层级) + 缺失 proc 的补丁定义
#   -var:      一次性覆盖，同 profile 行
#   -strict:   有 unresolved 命令则 exit 1

python3 $S/sdc_qc.py file.evaluated.sdc                     # 纯文本
python3 $S/sdc_qc.py file.evaluated.sdc --json              # 机器可读
python3 $S/sdc_qc.py file.evaluated.sdc \
        --report file.qc.md --entry entry.tcl               # 标准化报告
python3 $S/sdc_qc.py file.evaluated.sdc --patterns bug.tsv  # 额外 bug 表
```

## 标准化报告（`*.qc.md`）

一次检查只产出于**一个文件**，固定四段结构：

| 段 | 内容 |
|----|------|
| 头部 | 检查对象 / 入口 / 时间 / 命令数 / **结论 PASS·WARN·FAIL** |
| 1. 展开摘要 | source 数、缺失 source 清单、ASSUME 表（项=值+原因）、ERROR、STUB |
| 2. 校验结果 | FAIL / WARN 明细表（检查项 + 出处 `f:line` + 命令） |
| 3. 已知 bug 模式命中 | 命中的已知模式汇总 |
| 4. 待办与建议 | 按结论给出的修复动作 |

报告是审计与交接的唯一载体，不需要再贴屏幕输出。

## 完整工作流

### 1. 准备 profile（必做）

flow 会注入但约束脚本里从不 `set` 的输入，必须显式给出，否则求值器会用
占位值并在 footer 标 ASSUME。照抄 `sdc_profile.example.tcl` 改值：

```tcl
set OPT_STAGE fc            ;# 决定 period_margin / cts_skew
set corner ss               ;# 决定 LUT 查表（用短名：ss/wc/ff/ml...）
set AON_TOP_HIER u_aon/     ;# 层级常量
# 缺失的 LUT proc：加载本仓库 examples/lut/ 的真实实现（拦截 source 兼容
# 其内部 "source -e -v"，quiet 模式不污染输出）：
source $SDCQC_ROOT/examples/lut/proc_obtain_max_tran_uncertainty_from_LUT.tcl
```

**铁律**：不要为了"跑通"而猜数值。给不出正确答案的项宁可留空，让它在
`#@@ ASSUME` / `#@@ ERROR` 里显式暴露，也不要静默编一个。

### 2. 求值展开并审阅标记行

```bash
tclsh sdc_eval_expand.tcl -entry cs32k782_top.func.tcl -profile myproj.profile.tcl
```

然后**必读**输出里的 `#@@ ERROR` 与 `#@@ ASSUME`：

- `#@@ ERROR f:line :: ...` → 有命令没求值成功，必须修（补 proc / 补变量）。
- `#@@ ASSUME x = __UNSET_x__ :: auto-detected` → 某变量是**整个工作区都没
  set** 的（flow/config 注入），确认该在哪补。
- `#@@ ASSUME` 里 `FILE missing: ...` → 缺的是文件（如 LUT proc 文件），按
  项目实际情况决定是否补。
- `#@@ MISSING-SOURCE <path>` → source 目标不在工作区，命令不在输出里。

### 3. 数值正确性校验

```bash
python3 sdc_qc.py out.evaluated.sdc
```

或直接用 `sdc_qc_run.sh` 一键跑（展开 + 校验 + 打包报告），见"命令速查"。

FAIL 项逐个核：

| FAIL | 典型原因 | 处置 |
|------|----------|------|
| 负 uncertainty | 表达式本身为负（`(105M/2 - 35M)`） | 修表达式；别用绝对值掩盖 |
| `static` in set_case_analysis | stale RTL hook | 改 0/1 |
| 选项空值 | 上游变量空导致 `-from  -to` | 追变量 |
| 残留 `${var}` | 有命令没被求值到 | 看 `#@@ ERROR` |

### 4. 与 FC/DC 交付

扁平 SDC 可直接 `source`，出处注释 (`;# file:line`) 保留，审计方便。
**不要**把 `#@@` 注解行当成 SDC 提交给工具（它们本来就是注释，无副作用）。

## 已知 bug 模式（本仓库实战积累，新增按此登记）

| 模式 | 判定 | 说明 |
|------|------|------|
| `set_case_analysis static` | FAIL | 合法值仅 0/1 |
| `-19.85` 级别负 uncertainty | FAIL | 工具不报错但精度污染 |
| 整数除法 `period_margin*1000/300` | FAIL(手查) | `expr` 无浮点除法符号 |
| `$commond` 拼写错 | WARN(手查) | 条件永不成立，约束静默丢失 |
| i2s source 被注释 | WARN(手查) | 看 IO_constraint 的 source 链 |

## 边界

- 本 skill 覆盖**约束文件本身的正确性与可交付性**，不覆盖：时序 signoff 结论
  判读、工艺库参数、以及 FC/DC 全流程操作（后者用 fc-pr-guide skill）。
- stub 返回字符串而非真 collection，`-of`/`filter` 等按名字透传；对依赖
  `filter` 结果数量的逻辑（如 CSR 位宽遍历），需要人工核对 `#@@ STUB`
  使用次数是否合理。

## 回答风格

- 结论必须有出处：数值变化给出"哪个文件哪一行表达式算出这个数"。
- ASSUME/ERROR 先讲"缺文件 vs 没 set"，再给修复动作。
- 拿不准的数值直接说拿不准，不要让用户误以为占位值已经是正确配置。
