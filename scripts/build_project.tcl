# ==============================================================================
# 🚀 自动化 Vivado 综合/布线/生成比特流 Tcl 脚本 (带防御机制纯净版)
# ==============================================================================

# ------------------------------------------------------------------------------
# ⚙️ 第一部分：用户配置区 (换工程只改这里！)
# ------------------------------------------------------------------------------
# 【填写你的工程名字】 不要带空格和中文！
set prj_name "zynq_sdr_core" 

# 【填写你的 FPGA 芯片精确型号】 
set part_name "xc7z020clg400-2" 

# 【填写你的目录结构】 通常不需要改，我们约定俗成
set work_dir "./workspace"
set rtl_dir  "./rtl"
set xdc_dir  "./xdc"
set bd_script "./scripts/sdr_bd_design.tcl" 

# 【核心修复】：定义日志前缀，利用反斜杠转义方括号，防止 Tcl 将其当成命令执行！
set TAG "\[USER_LOG\]"

# ------------------------------------------------------------------------------
# 🧹 第二部分：环境清理与工程创建
# ------------------------------------------------------------------------------
puts "$TAG [clock format [clock seconds] -format {%Y-%m-%d %H:%M:%S}] | 脚本启动！"

# 防御机制：如果发现以前的旧工程，毫不留情地铲平（防止缓存幽灵 Bug）
if {[file exists $work_dir]} {
    puts "$TAG 发现旧的 workspace，正在执行赛博超度..."
    file delete -force $work_dir
}

puts "$TAG 正在为您建造赛博兵工厂 (创建工程: $prj_name)..."
create_project $prj_name $work_dir -part $part_name -force

# ------------------------------------------------------------------------------
# 📂 第三部分：吃进源码与约束 (带报错警告)
# ------------------------------------------------------------------------------
puts "$TAG 正在装载 RTL 弹药库..."
# glob -nocomplain 意思是找不到文件别直接报错崩溃，返回空列表让我自己处理
set rtl_files [glob -nocomplain $rtl_dir/**/*.v $rtl_dir/*.v]

if {[llength $rtl_files] == 0} {
    puts "$TAG 致命错误：在 $rtl_dir 目录下连一根 Verilog 的毛都没找到！你确定代码放对位置了？"
    exit 1
} else {
    add_files $rtl_files
    puts "$TAG 成功装载 [llength $rtl_files] 个 RTL 源文件！"
}

puts "$TAG 正在加载物理与时序约束 (XDC)..."
set xdc_files [glob -nocomplain $xdc_dir/*.xdc]
if {[llength $xdc_files] == 0} {
    puts "$TAG 警告：没有找到任何 .xdc 约束文件！如果这不是纯仿真工程，下板绝对会寄！"
} else {
    add_files -fileset constrs_1 $xdc_files
    puts "$TAG 成功加载约束文件！"
}

# ------------------------------------------------------------------------------
# 🧩 第四部分：Zynq 特供 —— 重建 Block Design 连线图
# ------------------------------------------------------------------------------
# 防御机制：判断你到底有没有用 Tcl 导出的 BD 图
if {[file exists $bd_script]} {
    puts "$TAG 探测到 Zynq BD 连线图纸，终末地电工正在帮你连线..."
    source $bd_script
    # 让 Vivado 自动给 BD 图包一层 Verilog 的壳（顶层 Wrapper）
    make_wrapper -files [get_files *.bd] -top -import
    puts "$TAG BD 连线图纸重建并包装完毕！"
} else {
    puts "$TAG 提示：未检测到 $bd_script，本工程视为纯 FPGA 逻辑工程跑到底。"
}

# ------------------------------------------------------------------------------
# 🔥 第五部分：跑综合 (Synthesis) —— 让电脑开始冒烟
# ------------------------------------------------------------------------------
puts "$TAG 开始执行逻辑综合 (Synthesis)... 冲杯咖啡等一下"
# -jobs 8 代表压榨你电脑的 8 个 CPU 核心去算，根据你的电脑配置可改成 4 或 16
launch_runs synth_1 -jobs 8
wait_on_run synth_1

# 防御机制：检查综合是不是炸了
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    puts "$TAG 综合似了喵。。。请立刻查看报错信息！"
    exit 1
}
puts "$TAG 综合通过了喵"

# ------------------------------------------------------------------------------
# 🕸️ 第六部分：跑布局布线 (Implementation)
# ------------------------------------------------------------------------------
puts "$TAG 开始执行布局布线 (Implementation)... 这是最耗时的，可以去刷会儿 B站"
launch_runs impl_1 -jobs 8
wait_on_run impl_1

if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    puts "$TAG 布局布线似了喵。。。"
    exit 1
}
puts "$TAG 布局布线没似喵！"

# ------------------------------------------------------------------------------
# ⚡ 第七部分：生成最终比特流 (Bitstream) 与 硬件平台 (XSA)
# ------------------------------------------------------------------------------
# puts "$TAG 正在凝聚最终天地精华，生成 Bitstream..."
# launch_runs impl_1 -to_step write_bitstream -jobs 8
# wait_on_run impl_1

# puts "$TAG 正在打包 Zynq 硬件平台 (XSA)，这是给写 C 语言的队友用的..."
# 只有 Zynq 才需要这一步，把硬件信息打包给 Vitis 软件
# write_hw_platform -fixed -include_bit -force -file ${work_dir}/${prj_name}.xsa

puts "$TAG ======================================================="
puts "$TAG 你过关！"
puts "$TAG 你的 Bitstream 藏在: ${work_dir}/${prj_name}.runs/impl_1/"
# puts "$TAG 队友的 XSA 包位于: ${work_dir}/${prj_name}.xsa"
puts "$TAG ======================================================="