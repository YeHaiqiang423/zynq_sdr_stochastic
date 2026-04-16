`timescale 1ns / 1ps
// 模块简介：eth_crc32_8b 是一个8位并行输入的循环冗余校验（CRC32）硬件加速引擎。
// 在无线通信和以太网（如 RGMII/MAC 层）中，数据在传输过程中极易因为噪声、干扰发生比特翻转（0变1，1变0）。
// CRC 就像是给数据包加上了一把“数学指纹锁”：发送方计算出一段数据的 CRC 附加在尾部；
// 接收方收到后重新计算一次，如果两次的 CRC 指纹匹配，就说明数据完整无误。

module eth_crc32_8b (
    input  wire        i_clk,       // 时钟信号
    input  wire        i_rst_n,     // 复位信号，低电平有效
    input  wire [7:0]  i_data,      // 输入待校验8位数据
    input  wire        i_valid,     // 原 crc_en：使能/有效标志
    input  wire        i_clear,     // 原 crc_clr：数据复位信号
    output reg  [31:0] o_crc_data,  // 原 crc_data：当前CRC校验值
    output wire [31:0] o_crc_next   // 原 crc_next：下一次的CRC校验值
);

    // 输入数据高低位翻转
    wire [7:0] data_t;
    assign data_t = {i_data[0], i_data[1], i_data[2], i_data[3], 
                     i_data[4], i_data[5], i_data[6], i_data[7]};

    // CRC32 多项式展开逻辑 (保持你原有的逻辑不变)
    assign o_crc_next[0]  = o_crc_data[24] ^ o_crc_data[30] ^ data_t[0] ^ data_t[6];
    assign o_crc_next[1]  = o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[0] ^ data_t[1] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[2]  = o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[0] ^ data_t[1] ^ data_t[2] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[3]  = o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[27] ^ o_crc_data[31] ^ data_t[1] ^ data_t[2] ^ data_t[3] ^ data_t[7];
    assign o_crc_next[4]  = o_crc_data[24] ^ o_crc_data[26] ^ o_crc_data[27] ^ o_crc_data[28] ^ o_crc_data[30] ^ data_t[0] ^ data_t[2] ^ data_t[3] ^ data_t[4] ^ data_t[6];
    assign o_crc_next[5]  = o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[27] ^ o_crc_data[28] ^ o_crc_data[29] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[0] ^ data_t[1] ^ data_t[3] ^ data_t[4] ^ data_t[5] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[6]  = o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[28] ^ o_crc_data[29] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[1] ^ data_t[2] ^ data_t[4] ^ data_t[5] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[7]  = o_crc_data[24] ^ o_crc_data[26] ^ o_crc_data[27] ^ o_crc_data[29] ^ o_crc_data[31] ^ data_t[0] ^ data_t[2] ^ data_t[3] ^ data_t[5] ^ data_t[7];
    assign o_crc_next[8]  = o_crc_data[0]  ^ o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[27] ^ o_crc_data[28] ^ data_t[0] ^ data_t[1] ^ data_t[3] ^ data_t[4];
    assign o_crc_next[9]  = o_crc_data[1]  ^ o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[28] ^ o_crc_data[29] ^ data_t[1] ^ data_t[2] ^ data_t[4] ^ data_t[5];
    assign o_crc_next[10] = o_crc_data[2]  ^ o_crc_data[24] ^ o_crc_data[26] ^ o_crc_data[27] ^ o_crc_data[29] ^ data_t[0] ^ data_t[2] ^ data_t[3] ^ data_t[5];
    assign o_crc_next[11] = o_crc_data[3]  ^ o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[27] ^ o_crc_data[28] ^ data_t[0] ^ data_t[1] ^ data_t[3] ^ data_t[4];
    assign o_crc_next[12] = o_crc_data[4]  ^ o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[28] ^ o_crc_data[29] ^ o_crc_data[30] ^ data_t[0] ^ data_t[1] ^ data_t[2] ^ data_t[4] ^ data_t[5] ^ data_t[6];
    assign o_crc_next[13] = o_crc_data[5]  ^ o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[27] ^ o_crc_data[29] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[1] ^ data_t[2] ^ data_t[3] ^ data_t[5] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[14] = o_crc_data[6]  ^ o_crc_data[26] ^ o_crc_data[27] ^ o_crc_data[28] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[2] ^ data_t[3] ^ data_t[4] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[15] = o_crc_data[7]  ^ o_crc_data[27] ^ o_crc_data[28] ^ o_crc_data[29] ^ o_crc_data[31] ^ data_t[3] ^ data_t[4] ^ data_t[5] ^ data_t[7];
    assign o_crc_next[16] = o_crc_data[8]  ^ o_crc_data[24] ^ o_crc_data[28] ^ o_crc_data[29] ^ data_t[0] ^ data_t[4] ^ data_t[5];
    assign o_crc_next[17] = o_crc_data[9]  ^ o_crc_data[25] ^ o_crc_data[29] ^ o_crc_data[30] ^ data_t[1] ^ data_t[5] ^ data_t[6];
    assign o_crc_next[18] = o_crc_data[10] ^ o_crc_data[26] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[2] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[19] = o_crc_data[11] ^ o_crc_data[27] ^ o_crc_data[31] ^ data_t[3] ^ data_t[7];
    assign o_crc_next[20] = o_crc_data[12] ^ o_crc_data[28] ^ data_t[4];
    assign o_crc_next[21] = o_crc_data[13] ^ o_crc_data[29] ^ data_t[5];
    assign o_crc_next[22] = o_crc_data[14] ^ o_crc_data[24] ^ data_t[0];
    assign o_crc_next[23] = o_crc_data[15] ^ o_crc_data[24] ^ o_crc_data[25] ^ o_crc_data[30] ^ data_t[0] ^ data_t[1] ^ data_t[6];
    assign o_crc_next[24] = o_crc_data[16] ^ o_crc_data[25] ^ o_crc_data[26] ^ o_crc_data[31] ^ data_t[1] ^ data_t[2] ^ data_t[7];
    assign o_crc_next[25] = o_crc_data[17] ^ o_crc_data[26] ^ o_crc_data[27] ^ data_t[2] ^ data_t[3];
    assign o_crc_next[26] = o_crc_data[18] ^ o_crc_data[24] ^ o_crc_data[27] ^ o_crc_data[28] ^ o_crc_data[30] ^ data_t[0] ^ data_t[3] ^ data_t[4] ^ data_t[6];
    assign o_crc_next[27] = o_crc_data[19] ^ o_crc_data[25] ^ o_crc_data[28] ^ o_crc_data[29] ^ o_crc_data[31] ^ data_t[1] ^ data_t[4] ^ data_t[5] ^ data_t[7];
    assign o_crc_next[28] = o_crc_data[20] ^ o_crc_data[26] ^ o_crc_data[29] ^ o_crc_data[30] ^ data_t[2] ^ data_t[5] ^ data_t[6];
    assign o_crc_next[29] = o_crc_data[21] ^ o_crc_data[27] ^ o_crc_data[30] ^ o_crc_data[31] ^ data_t[3] ^ data_t[6] ^ data_t[7];
    assign o_crc_next[30] = o_crc_data[22] ^ o_crc_data[28] ^ o_crc_data[31] ^ data_t[4] ^ data_t[7];
    assign o_crc_next[31] = o_crc_data[23] ^ o_crc_data[29] ^ data_t[5];

    // 时序逻辑：状态更新
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_crc_data <= 32'hFFFF_FFFF;
        end else if (i_clear) begin
            o_crc_data <= 32'hFFFF_FFFF;
        end else if (i_valid) begin
            o_crc_data <= o_crc_next;
        end
    end

endmodule