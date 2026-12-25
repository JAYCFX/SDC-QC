# SDC-QC — SDC Quality Check Toolchain

把"source 递归展开 + 变量求值 + 扁平化可 source SDC + 数值/语义校验"沉淀成一套
可复用的 SDC 质量检查工具。原始约束一个字节都不改；产出的是**求值后的扁平
SDC**，任何 dc_shell / pt_shell / fc_shell 都能直接 source。

## 它解决什么问题

约束文件通常是多文件 + 变量 + proc 的结构：

```tcl
set period_margin 0.85
create_clock -name clk_pll0 -period [expr ${period_margin}*1000/303.0] ...   ;# → 2.80528 ns
set_clock_uncertainty -setup [expr $setup_margin + $cts_skew + $jitter + $timing_margin] ...
```

问题：

1. 工具在 `read_sdc` 时报"unable to resolve"，却从不告诉你**哪个变量**算出了
   离谱的周期/余量；
2. 变量从不在本工程里 `set`（由 flow/config 注入），人肉检查必漏；
3. 有的文件不在工作区（`proc_obtain_max_tran_uncertainty_from_LUT.tcl`），缺
   少后整条链静默坏掉。

SDC-QC 的做法：**在 tclsh 里真正把脚本跑一遍**（工具命令全部 stub 成返回字符串），
于是每个变量、每个表达式、每个 proc 都被求值到最终数字，输出里只剩 SDC 命令本身。

## 你的待检查件放哪

**待检查的约束（.tcl/.sdc）、profile、产物**都放在**你自己的约束工程目录**里，
本仓库（SDC-QC）只装工具代码与参考实现，不含任何项目私有数据：

```
~/proj_xxx/constraints/
├── top.func.tcl              # 待检查入口（-entry 指向这里）
├── top.func.clock.tcl        # source 链兄弟文件
├── myproj.profile.tcl        # 项目专属 profile（-profile）
└── qc/
    ├── top.func.evaluated.sdc # 产物：扁平可 source SDC
    └── top.func.qc.md         # 产物：标准化 QC 报告（意见+结果一个文件）
```

使用时（一键）：

```bash
bash .opencode/skills/sdc-qc/scripts/sdc_qc_run.sh \
     -entry   ~/proj_xxx/constraints/top.func.tcl \
     -profile ~/proj_xxx/constraints/myproj.profile.tcl \
     -outdir  ~/proj_xxx/constraints/qc
# -> qc/top.func.evaluated.sdc + qc/top.func.qc.md, exit 0 = PASS
```

## 用法（分步）

```bash
# 1. 生成一个 project profile（flow 输入 + 缺失 proc 的补丁），见
#    .opencode/skills/sdc-qc/scripts/sdc_profile.example.tcl，照抄改值即可
cp .opencode/skills/sdc-qc/scripts/sdc_profile.example.tcl myproj.profile.tcl

# 2. 求值展开 → 产出 <entry>.evaluated.sdc
tclsh .opencode/skills/sdc-qc/scripts/sdc_eval_expand.tcl \
      -entry <constraints>/<top>.func.tcl \
      -profile myproj.profile.tcl \
      -out myproj.evaluated.sdc

# 3. 质量校验（不修改文件）
python3 .opencode/skills/sdc-qc/scripts/sdc_qc.py myproj.evaluated.sdc
python3 .opencode/skills/sdc-qc/scripts/sdc_qc.py myproj.evaluated.sdc --json
python3 .opencode/skills/sdc-qc/scripts/sdc_qc.py myproj.evaluated.sdc --patterns extra_bugs.tsv

# 4. 打包成标准化报告（单个 .qc.md）
python3 .opencode/skills/sdc-qc/scripts/sdc_qc.py myproj.evaluated.sdc \
        --report myproj.qc.md --entry <constraints>/<top>.func.tcl
```

### 回归样例

```bash
bash .opencode/skills/sdc-qc/scripts/sdc_qc_run.sh \
     -entry   examples/regression/entry.tcl \
     -profile examples/regression/qctest.profile.tcl
# -> examples/regression/qc/entry.evaluated.sdc + entry.qc.md, verdict PASS
```

## 真实 LUT 数据（examples/lut/）

约束脚本常依赖 `proc_obtain_max_tran_uncertainty_from_LUT.tcl`（+ `lut.tcl`），
但文件不在工作区——这是之前 `#@@ MISSING-SOURCE` 的根源。本仓库把它作为
**参考实现** 放进 `examples/lut/`：

- `proc_obtain_max_tran_uncertainty_from_LUT.tcl` — 定义 `select_lut_array_name` /
  `interpolate_lut`，并自带 `common_corner_params`（tc/ss/ff/ml/... 短名）
- `lut.tcl` — 9T/12T 的 setup/hold margin 查表数组

profile 里通过 **求值器的拦截 source** 加载它即可（拦截器吞掉内部工具语法
`source -e -v`），corner 查表全走真实数值，不再用占位：

```tcl
# profile 里：
set __SDCQC_LUT /path/to/SDC-QC/examples/lut/proc_obtain_max_tran_uncertainty_from_LUT.tcl
if {[file exists $__SDCQC_LUT]} { source $__SDCQC_LUT }
```

> 注意：`select_lut_array_name` 按**短名**（`ss`/`wc`/`ff`…）映射 LUT 数组，
> 若你的 flow 传全名（如 `ss_0p99v_125c`）会被归到 ss 查表。这是真实项目约定，
> 不是 bug；换 corner 时留意。

## 真实工程样例（examples/cs32k782_top/）

一个完整的真实约束工程（CS32K782 TOP，`OPT_STAGE=fc` / `corner=ss`），
用来演示对真实多文件 + 变量 + proc 约束跑完整检查：

```bash
bash .opencode/skills/sdc-qc/scripts/sdc_qc_run.sh \
     -entry   examples/cs32k782_top/cs32k782_top.func.tcl \
     -profile examples/cs32k782_top/cs32k782_top.profile.tcl
# -> examples/cs32k782_top/qc/ 下生成 evaluated.sdc + qc.md（qc/ 不进版本库）
```

已知结论（`OPT_STAGE=fc` / `corner=ss` / `TIMING_CHK=IO`）：
- 2354 条展开命令，0 unresolved
- **FAIL 5**：`set_case_analysis static` ×3（case.tcl:178/184/211）、
  `set_false_path -from -to`（timing_excep.tcl:10，stub 空集合所致）、
  **负 uncertainty −19.875**（func.tcl:154，`105M/2 − 35M` 公式为负）
- **WARN 42**：qspi/xspi/JTAG 的 `-min -2` 等负 IO delay（接口 hold 裕度，预期）

profile 里的 `__SDCQC_LUT` 是绝对路径，clone 后按你本机位置改一行即可。

## 标准化报告（`*.qc.md`）

`sdc_qc_run.sh` 一次跑完展开 + 校验，把**检查意见和结果打包成一个文件**，
固定四段：

1. **头部** — 检查对象/入口/时间/命令数与注解行数/**结论 `PASS·WARN·FAIL`**
2. **展开摘要** — source 数、缺失 source 清单、ASSUME 表（项|值|原因）、ERROR、STUB
3. **校验结果** — FAIL / WARN 明细表（检查项 + 出处 `f:line` + 命令原文）
4. **已知 bug 模式命中** + **待办与建议** — 按结论给出修复动作

产物命名固定，不需要再额外贴屏幕输出：

```
<outdir>/<stem>.evaluated.sdc    扁平可 source SDC
<outdir>/<stem>.qc.md            标准化 QC 报告
```

## 产出文件（`*.evaluated.sdc`）

- 每行都是**求值后的真实 SDC 命令**，无 `set`、无 `${var}`；
- 行尾保留出处注释：`create_clock ... ;# clock.tcl:35`；
- `#@@` 开头的行是 QC 注解（不是 SDC）：
  - `#@@ SOURCE <path>` / `#@@ MISSING-SOURCE <path>` — source 链与缺失文件
  - `#@@ ERROR <file>:<line> :: <msg>` — 求值失败的命令（必须处理）
  - `#@@ ASSUME <var> = <value> :: <reason>` — 生成器不得已定的值，footer 汇总
  - `#@@ STUB <cmd> = <count>@<first use>` — 被 stub 的后端命令使用次数

### 关于 ASSUME

任何**本工程/tool 从未 set 的变量**都会被自动检测并以
`__UNSET_<name>__` 占位 + 一条 ASSUME 记录——绝不会静默变成貌似合理的数字。
footer 按"缺文件"与"没 set"分类，一眼看出要补哪里。

## 校验器检查项（`sdc_qc.py`）

| # | 检查 | 判定 |
|---|------|------|
| 1 | 残留变量 `$\{var}` | FAIL |
| 2 | 残留裸 `set <var>` | FAIL |
| 3 | 选项空值（`-from` 无值/`-to` 被吞） | FAIL |
| 4 | 负数周期/uncertainty/delay | FAIL/WARN |
| 5 | `set_case_analysis` 非 0/1（如 `static`） | FAIL |
| 6 | 每条命令 `info complete` 可解析 | FAIL |
| 7 | 自定义 bug 表（--patterns） | 自定 |
| 8 | 出处注释完整性 | WARN |

负数 uncertainty 是重点：`set_clock_uncertainty -setup -19.858 ...` 这种
表达式算出来的负值，工具不会报错，但时序精度已被污染——校验器直接标 FAIL。

## 组件

```
.opencode/skills/sdc-qc/
  SKILL.md                  # 作为 OpenCode skill 使用的完整工作流说明
  scripts/
    sdc_qc_run.sh             # 一键驱动：展开 + 校验 + 打包报告（推荐入口）
    sdc_eval_expand.tcl       # 求值展开器（主入口）
    sdc_tool_stub.tcl         # 工具命令 stub（get_pins/get_clocks/all_clocks...）
    sdc_profile.example.tcl   # profile 模板（flow 输入 + 缺失 proc 补丁）
    sdc_qc.py                 # 质量校验器 + `--report` 标准化报告生成
examples/lut/                 # 真实 LUT 参考实现（proc + 查表）
examples/regression/          # 最小回归样例（干净 PASS 版 entry + profile）
examples/cs32k782_top/        # 真实工程样例（完整约束集 + 项目 profile）
```
本仓库同时是一个 OpenCode skill：克隆或者软链到工作区的 `.opencode/skills/`
下后，助手就能按 `SKILL.md` 的工作流自动执行 SDC 质量检查（`autoinvoke: true`）。

## 已知 bug 模式（本项目实战发现）

| 位置 | 现象 | 说明 |
|------|------|------|
| `func.tcl:24` | `1000/300` 整数除法 = 3 | Tcl `expr` 只有除法符，无浮点除法→周期错 |
| `case.tcl` | 5 处 `set_case_analysis static` | `static` 是 stale RTL hook，非法值 |
| `timing_excep.tcl:154` | `(105M_period/2 - 35M_period)` = **-19.858** | 表达式本身为负，工具不报错 |
| `i2s.slave.cons.tcl:136` | `$commond` 拼写错（应为 `$command`） | 条件永不成立 |
| `IO_constraint.tcl:74-75` | i2s master/slave source 被注释 | 当前流程根本不引入 i2s 约束 |

## 许可

内部使用。本仓库不含任何项目的原始约束数据。
