`timescale 1ns / 1ps

module tb_eth_crc32_8b;

    // --- 信号定义 ---
    logic        clk;
    logic        rst_n;
    logic [7:0]  data_in;
    logic        data_valid;
    logic        data_clear;
    logic [31:0] crc_out;
    logic [31:0] crc_next;

    // --- 模块例化 ---
    eth_crc32_8b u_crc32 (
        .i_clk      (clk),
        .i_rst_n    (rst_n),
        .i_data     (data_in),
        .i_valid    (data_valid),
        .i_clear    (data_clear),
        .o_crc_data (crc_out),
        .o_crc_next (crc_next)
    );

    // --- 时钟生成 (100MHz) ---
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // --- 发送数据的 Task ---
    task send_byte(input logic [7:0] byte_to_send);
        @(posedge clk);
        data_valid = 1;
        data_in    = byte_to_send;
    endtask

    // --- 主测试流程 ---
    initial begin
        // 波形转储配置 
        $dumpfile("sim_result.vcd"); 
        $dumpvars(0, tb_eth_crc32_8b);

        // 初始化
        rst_n      = 0;
        data_clear = 0;
        data_valid = 0;
        data_in    = 8'h00;

        // 复位释放
        #25 rst_n = 1;
        #10;

        // 测试序列 1：连续发送几个字节
        $display("[%0t] Starting Test Sequence 1...", $time);
        send_byte(8'hDE);
        send_byte(8'hAD);
        send_byte(8'hBE);
        send_byte(8'hEF);
        
        // 停止发送
        @(posedge clk);
        data_valid = 0;
        
        #50;
        // 测试序列 2：清空后重新计算
        $display("[%0t] Clearing CRC...", $time);
        @(posedge clk);
        data_clear = 1;
        @(posedge clk);
        data_clear = 0;

        send_byte(8'h55);
        send_byte(8'hAA);
        @(posedge clk);
        data_valid = 0;

        #100;
        $display("[%0t] Simulation Finished!", $time);
        $finish; 
    end

endmodule