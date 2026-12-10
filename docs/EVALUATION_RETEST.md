# 重测入口与已恢复的评测方法

本页题号均使用 v1.0 公开编号；历史服务器收据内部仍保留旧 runtime_id，见 [题号映射](../task-id-map.json)。

维护者重测入口是 `python3 -B dvbench.py retest`，实现位于
`maintainer/retest.py` 和 `maintainer/evaluation_repairs.py`。
入口在执行前自动安装修复，记录有效源代码、任务与候选文件摘要，并要求全新的输出目录。
不能用过去的完成文件代替本次执行，也不重新生成或修改候选。
该入口覆盖下表中的修复阶段；没有资格绑定的任务/阶段会明确拒绝，不会退回可能不适用的通用执行器。

## 已纳入的修复

| 范围 | 默认采用的方法 |
|---|---|
| dv-015 | 同步 profile 状态，保留被 sources.f 引用的 profile 源路径，完整处理三个公开配置 |
| dv-049 D | 独立解析自包含模型模块；真实 VCS 添加 `-ignore initializer_driver_checks`，其他诊断保留 |
| dv-025 E/覆盖 | 使用 `-cm_libs yv+celldefine`，保持原生四项与 `-cm_line contassign` |
| dv-051、dv-042 B/C | 明确的逗号分隔接口列表转换为等价解析视图；R-ID 仅作追溯，语义仍由固定 rubric 判定 |
| dv-035 | 参数化单实例按完整公开矩阵分别 elaboration 和编译；`-pvalue+` 与解析参数一致；覆盖按 covered/total 汇总 |
| dv-054 | 使用真实参数 profile、共享冻结模型；静态枚举兼容和限定的标量/单比特表示兼容；原 VCS 编译不放宽 |
| dv-036 D | 允许不接入回放的附加输出，所有公开端口、方向、位宽和参数继续精确匹配；不允许附加输入 |
| dv-063 D | 区分模型源码默认参数与回放实际覆盖参数，不再把合法默认值判为接口错误 |
| dv-062 | 固定初始化数据采用显式 16 文件白名单，golden feedback 与 E worker 不挂载历史 oracle、样例输出和测试文档 |
| dv-075 | 完整 BE16/LE256 两实例；在 RTL 用法核验后接受等价 little-endian 表示；缺任一配置不算完整覆盖 |
| dv-077 D | 携带公开类型包；静态赋值兼容诊断交给原生 VCS；私有 `table` 标识符仅在解析副本中改名，真实编译使用原字节 |
| dv-076 | 声明固定固件的数据目录，golden feedback、E 和覆盖率均挂载同一 `program3.hex`；避免未加载程序却继续产生覆盖率结果 |
| dv-081、dv-087 | 使用声明的 `native_instance_range`，不能把实例数错误限制为参数矩阵长度 |
| 共用 E | 流式读取完整压缩日志，接受不同 UVM_INFO tag 中的标准完成消息；仍要求正常终止及完整错误汇总 |

这些是维护侧技术适配。候选真实编译失败、验证错误、超时、服务错误与未测覆盖分别保留。
覆盖缺分母不变成实测 0 或 100%；某个 profile 未测不能缩小分母。

## 在已配置的评测服务器上使用

该入口连接已校准的私有评估 runtime。设置它的根目录后，使用维护侧任务和已有冻结提交：

```bash
export DVBENCH_QUALIFIED_RUNTIME=/absolute/path/to/qualified-runtime
python3 -B dvbench.py retest \
  --task-root /absolute/path/to/maintainer/tasks/dv-075 \
  --submission /absolute/path/to/frozen-submission \
  --output "$DVBENCH_QUALIFIED_RUNTIME/infrastructure/retests/new-run-075" \
  --node coverage
```

`coverage` 重新执行 golden seeds 1/7/42 并实际 URG merge。
`E+coverage` 还执行固定 m1～m10 的全部 seeds；`D` 使用该任务已校准的三组独立输入历史。
`--check-only` 仅做预检，不是动态评测通过。B/C 还必须提供 `--public-root`。
不要把 `--profile-index` 的局部诊断当完整 dv-035 题级结果；正常题级调用不指定该参数。

运行器输出 `retest-binding.json`、有效工具源、逐单元编译/仿真收据与最终结果。
外部服务调用此入口时应保存这些文件，把 `INFRA_ATTENTION` 与真实候选失败分别上报。
不得绕回旧临时补测脚本或只导入历史分数。在线 feedback 的编译及实例解析也必须采用同一修复策略。

## 2026-11-29 服务器回归记录

本轮从空目录执行，保留冻结候选原始字节。历史输入预检 82/82 通过，覆盖 13 道题、14 个题目阶段组合；
预检不等同于所有阶段的原生动态回归。14 项修复单元测试和 9 项参数/原生编译正反控制通过。
dv-015、dv-049、dv-025、dv-035、dv-054、dv-036、dv-075、dv-077 的代表输入完成新的 VCS 执行，最终收据审计 46/46 通过。
其中 dv-015、dv-054 各覆盖三个 profile、三个 seeds；dv-035 额外验证非默认 8×12 参数，
dv-075 额外验证整数 0 的 endian 表示；dv-077 的正例复现历史测量，反例仍被原生编译拒绝。

dv-025 完成 golden 与十个 mutant 的三 seeds 全矩阵（33/33），golden 全通过，检出 7/10 mutant。
四项覆盖 covered/total 分别为 LINE 294/307、COND 8/8、BRANCH 50/55、TOGGLE 3064/3402。
33 次编译均携带 `-cm_libs yv+celldefine`；三个 golden 编译还核验四项插桩和 `-cm_line contassign`。
mutant 检测执行不要求启用覆盖插桩。

完整服务器证据位于 qualified runtime 下的
`infrastructure/controls/retest-release-20261129-v1/final-validation.json`，
同目录保留预检、正反控制、原生执行与最终结果。该记录仅资格确认上述已执行范围。

## 对外交付边界

上述 `retest` 是旧私有 runtime 的复测兼容入口。新部署应使用
[内置评估后端](BUILTIN_BACKEND.md)，其共享编译、原生接口、覆盖率及独立回放代码已随仓库交付，
无需复制旧服务器的临时修复目录。95 题独立回放资产已安装，完整动态交付验收仍在进行。
VCS/URG 授权、Python 解析器依赖与容器环境仍需由服务部署方提供。
`--runtime-root` 不会自动迁移旧 runtime 中的绝对路径。入口会拒绝与所选部署不一致的后端，
而不是静默调用旧机器。外部服务的 `verify` RPC 也不会因复制本仓库文件自动升级。

对外宣布可复现前，必须在目标部署从空输出目录执行回归，核对实际 argv、三个 seeds、所有参数
profiles、覆盖分母及非法控制结果；把后端依赖迁移、在线 feedback 接入与目标机器验收列为单独发布条件。
现有服务器的修复回归不能替代另一台机器的验收。
