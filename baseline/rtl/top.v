module top(
    input         clk_100m, // 板载100MHz时钟
    input         reset,    // 复位按键，高有效
    input  [7:0]  sw,      // 8位拨码开关
    input  [4:0]  btn,     // 5个按键
    output [7:0]  led,     // 8位LED
    output [7:0]  seg,     // 数码管段码
    output [3:0]  an       // 数码管位选
);
    wire clk_50m;
    wire memread, memwrite;
    wire [31:0] adr, writedata;
    wire [7:0]  memdata;
    wire [4:0]  key_deb;
    wire [7:0]  seg_out, an_out;
    reg  reset_sync1, reset_sync2;

    // ========== 时钟二分频，修复初始值问题 ==========
    reg clk_div;
    initial clk_div = 1'b0;
    always @(posedge clk_100m) begin
        clk_div <= ~clk_div;
    end
    assign clk_50m = clk_div;

    // ========== 复位两级同步，消除亚稳态 ==========
    always @(posedge clk_50m) begin
        reset_sync1 <= reset;
        reset_sync2 <= reset_sync1;
    end
    wire sys_rst = reset_sync2;

    // ========== 按键消抖 ==========
    key_debounce debounce(
        .clk(clk_50m),
        .reset(sys_rst),
        .key_in(btn),
        .key_out(key_deb)
    );

    // ========== MIPS CPU实例 ==========
    mips_cpu cpu(
        .clk(clk_50m),
        .reset(sys_rst),
        .memdata(memdata),
        .memread(memread),
        .memwrite(memwrite),
        .adr(adr),
        .writedata(writedata)
    );

    // ========== 存储器+外设 ==========
    exmemory mem(
        .clk(clk_50m),
        .memwrite(memwrite),
        .adr(adr),
        .writedata(writedata),
        .memdata(memdata),
        .sw_in(sw),
        .key_in({3'b0, key_deb}),
        .led_out(led),
        .seg_data(seg_out),
        .an_data(an_out)
    );

    // ========== 数码管驱动 ==========
    seg7_driver seg7(
        .clk(clk_50m),
        .reset(sys_rst),
        .seg_data(seg_out),
        .an_data(an_out),
        .seg(seg),
        .an(an)
    );
endmodule


