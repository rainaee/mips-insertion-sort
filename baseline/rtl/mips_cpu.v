module mips_cpu #(parameter WIDTH = 32, REGBITS = 5)(
    input               clk, reset,
    input  [7:0]        memdata,    // 8位存储器数据总线，按字节访问
    output              memread, memwrite,
    output [WIDTH-1:0]  adr, writedata
);
    wire zero, alusrca, memtoreg, iord, pcen, regwrite, regdst;
    wire [1:0] pcsource, alusrcb, aluop;
    wire [3:0] irwrite;
    wire [2:0] alucont;
    wire [31:0] instr;

    alucontrol ac(
        .aluop(aluop),
        .funct(instr[5:0]),
        .alucont(alucont)
    );

    controller cont(
        .clk(clk),
        .reset(reset),
        .op(instr[31:26]),
        .zero(zero),
        .memread(memread),
        .memwrite(memwrite),
        .alusrca(alusrca),
        .memtoreg(memtoreg),
        .iord(iord),
        .pcen(pcen),
        .regwrite(regwrite),
        .regdst(regdst),
        .pcsource(pcsource),
        .alusrcb(alusrcb),
        .aluop(aluop),
        .irwrite(irwrite)
    );

    datapath #(WIDTH, REGBITS) dp(
        .clk(clk),
        .reset(reset),
        .memdata(memdata),
        .alusrca(alusrca),
        .memtoreg(memtoreg),
        .iord(iord),
        .pcen(pcen),
        .regwrite(regwrite),
        .regdst(regdst),
        .pcsource(pcsource),
        .alusrcb(alusrcb),
        .irwrite(irwrite),
        .alucont(alucont),
        .zero(zero),
        .instr(instr),
        .adr(adr),
        .writedata(writedata)
    );
endmodule
