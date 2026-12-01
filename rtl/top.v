module top #(parameter MEMFILE="memfile.dat", parameter integer DEBOUNCE_CYCLES=1000000, SCAN_CYCLES=50000)(
    input         clk_100m,
    input         reset,
    input  [7:0]  sw,
    input  [4:0]  btn,
    output [7:0]  led,
    output [7:0]  seg,
    output [3:0]  an
);
    wire clk_50m;
    wire [7:0] display_value; wire display_enable;
    wire memread, memwrite;
    wire [31:0] adr, writedata;
    wire [7:0]  memdata;
    wire [4:0]  key_deb;
    wire [7:0]  seg_out, an_out;
    reg  reset_sync1, reset_sync2;


    reg clk_div;
    initial clk_div = 1'b0;
    always @(posedge clk_100m) begin
        clk_div <= ~clk_div;
    end
    assign clk_50m = clk_div;


    always @(posedge clk_50m) begin
        reset_sync1 <= reset;
        reset_sync2 <= reset_sync1;
    end
    wire sys_rst = reset_sync2;


    key_debounce #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) debounce(
        .clk(clk_50m),
        .reset(sys_rst),
        .key_in(btn),
        .key_out(key_deb)
    );


    mips_cpu cpu(
        .clk(clk_50m),
        .reset(sys_rst),
        .memdata(memdata),
        .memread(memread),
        .memwrite(memwrite),
        .adr(adr),
        .writedata(writedata)
    );


    exmemory #(.MEMFILE(MEMFILE)) mem(
        .reset(sys_rst),
        .display_value(display_value),.display_enable(display_enable),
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


    seg7_driver #(.SCAN_CYCLES(SCAN_CYCLES)) seg7(
        .display_value(display_value),.display_enable(display_enable),
        .clk(clk_50m),
        .reset(sys_rst),
        .seg_data(seg_out),
        .an_data(an_out),
        .seg(seg),
        .an(an)
    );
endmodule
