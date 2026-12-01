module datapath #(parameter WIDTH = 32, REGBITS = 5)(
    input               clk, reset,
    input  [7:0]        memdata,
    input               alusrca, memtoreg, iord, pcen, regwrite, regdst,
    input  [1:0]        pcsource, alusrcb,
    input  [3:0]        irwrite,
    input  [2:0]        alucont,
    output              zero,
    output [31:0]       instr,
    output [WIDTH-1:0]  adr, writedata
);
    wire [REGBITS-1:0] ra1, ra2, wa;
    wire [WIDTH-1:0] pc, nextpc, md, rd1, rd2, wd, a, src1, src2;
    wire [WIDTH-1:0] aluresult, aluout, constx4, immext;

    // 指令寄存器：逐字节拼接32位指令
    flopen #(8) ir0(clk, irwrite[0], memdata, instr[7:0]);
    flopen #(8) ir1(clk, irwrite[1], memdata, instr[15:8]);
    flopen #(8) ir2(clk, irwrite[2], memdata, instr[23:16]);
    flopen #(8) ir3(clk, irwrite[3], memdata, instr[31:24]);

    // PC寄存器
    flopenr #(WIDTH) pcreg(clk, reset, pcen, nextpc, pc);

    // 数据缓冲寄存器：字节加载零扩展到32位
    flop #(WIDTH) mdr(clk, {24'b0, memdata}, md);
    flop #(WIDTH) areg(clk, rd1, a);
    flop #(WIDTH) wrd(clk, rd2, writedata);
    flop #(WIDTH) res(clk, aluresult, aluout);

    // 地址多路选择
    mux2 #(WIDTH) adrmux(pc, aluout, iord, adr);

    // 寄存器堆地址
    assign ra1 = instr[25:21];
    assign ra2 = instr[20:16];
    mux2 #(REGBITS) regmux(instr[20:16], instr[15:11], regdst, wa);

    // 立即数符号扩展
    assign immext = {{16{instr[15]}}, instr[15:0]};
    // 分支偏移左移2位
    assign constx4 = {immext[29:0], 2'b00};

    // ALU输入选择：PC自增步长为1（字节地址）
    mux2 #(WIDTH) src1mux(pc, a, alusrca, src1);
    mux4 #(WIDTH) src2mux(writedata, 32'd1, immext, constx4, alusrcb, src2);

    // ALU运算
    alu #(WIDTH) alunit(src1, src2, alucont, aluresult, zero);

    // PC下一个值选择
    mux4 #(WIDTH) pcmux(aluresult, aluout, {pc[31:28], instr[25:0], 2'b00}, 32'b0, pcsource, nextpc);

    // 写回数据选择
    mux2 #(WIDTH) wdmux(aluout, md, memtoreg, wd);

    // 寄存器堆实例
    regfile #(WIDTH, REGBITS) rf(clk, regwrite, ra1, ra2, wa, wd, rd1, rd2);
endmodule


