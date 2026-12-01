module controller(
    input        clk, reset,
    input  [5:0] op,
    input        zero,
    output reg   memread, memwrite, alusrca, memtoreg, iord,
    output       pcen,
    output reg   regwrite, regdst,
    output reg [1:0] pcsource, alusrcb, aluop,
    output reg [3:0] irwrite
);
    // 状态定义
    parameter FETCH1   = 4'b0000;
    parameter FETCH2   = 4'b0001;
    parameter FETCH3   = 4'b0010;
    parameter FETCH4   = 4'b0011;
    parameter DECODE   = 4'b0100;
    parameter MEMADR   = 4'b0101;
    parameter LBRD     = 4'b0110;
    parameter LBWR     = 4'b0111;
    parameter SBWR     = 4'b1000;
    parameter RTYPEEX  = 4'b1001;
    parameter RTYPEWR  = 4'b1010;
    parameter BEQEX    = 4'b1011;
    parameter JEX      = 4'b1100;
    parameter IEX      = 4'b1101;
    parameter IWR      = 4'b1110;
    parameter BNEEX    = 4'b1111; // 新增：BNE分支执行状态

    // 指令操作码定义
    parameter LBU   = 6'b100100;
    parameter SB    = 6'b101000;
    parameter RTYPE = 6'b000000;
    parameter BEQ   = 6'b000100;
    parameter BNE   = 6'b000101; // 新增：BNE指令操作码
    parameter J     = 6'b000010;
    parameter ADDI  = 6'b001000;
    parameter ANDI  = 6'b001100;
    parameter ORI   = 6'b001101;
    parameter SLTI  = 6'b001010;
    parameter JAL   = 6'b000011;

    reg [3:0] state, nextstate;
    reg pcwrite, pcwritecond;

    // 状态寄存器
    always @(posedge clk) begin
        if(reset) state <= FETCH1;
        else state <= nextstate;
    end

    // 下一状态逻辑
    always @(*) begin
        case(state)
            FETCH1: nextstate = FETCH2;
            FETCH2: nextstate = FETCH3;
            FETCH3: nextstate = FETCH4;
            FETCH4: nextstate = DECODE;
            DECODE: case(op)
                LBU, SB:         nextstate = MEMADR;
                RTYPE:           nextstate = RTYPEEX;
                BEQ:             nextstate = BEQEX;
                BNE:             nextstate = BNEEX; // 新增：BNE进入分支执行状态
                J:               nextstate = JEX;
                ADDI,ANDI,ORI,SLTI: nextstate = IEX;
                default:         nextstate = FETCH1;
            endcase
            MEMADR: case(op)
                LBU:   nextstate = LBRD;
                SB:    nextstate = SBWR;
                default: nextstate = FETCH1;
            endcase
            LBRD:    nextstate = LBWR;
            LBWR:    nextstate = FETCH1;
            SBWR:    nextstate = FETCH1;
            RTYPEEX: nextstate = RTYPEWR;
            RTYPEWR: nextstate = FETCH1;
            BEQEX:   nextstate = FETCH1;
            BNEEX:   nextstate = FETCH1; // 新增：BNE执行完返回取指
            JEX:     nextstate = FETCH1;
            IEX:     nextstate = IWR;
            IWR:     nextstate = FETCH1;
            default: nextstate = FETCH1;
        endcase
    end

    // 控制信号输出
    always @(*) begin
        pcwrite = 0; pcwritecond = 0; regwrite = 0; regdst = 0;
        memread = 0; memwrite = 0; alusrca = 0; memtoreg = 0; iord = 0;
        alusrcb = 2'b00; pcsource = 2'b00; aluop = 2'b00; irwrite = 4'b0000;

        case(state)
            FETCH1: begin
                memread = 1; irwrite = 4'b0001; alusrcb = 2'b01; pcwrite = 1;
            end
            FETCH2: begin
                memread = 1; irwrite = 4'b0010; alusrcb = 2'b01; pcwrite = 1;
            end
            FETCH3: begin
                memread = 1; irwrite = 4'b0100; alusrcb = 2'b01; pcwrite = 1;
            end
            FETCH4: begin
                memread = 1; irwrite = 4'b1000; alusrcb = 2'b01; pcwrite = 1;
            end
            DECODE: begin
                alusrcb = 2'b11;
            end
            MEMADR: begin
                alusrca = 1; alusrcb = 2'b10;
            end
            LBRD: begin
                memread = 1; iord = 1;
            end
            LBWR: begin
                memtoreg = 1; regwrite = 1;
            end
            SBWR: begin
                memwrite = 1; iord = 1;
            end
            RTYPEEX: begin
                alusrca = 1; aluop = 2'b10;
            end
            RTYPEWR: begin
                regdst = 1; regwrite = 1;
            end
            BEQEX: begin
                alusrca = 1; aluop = 2'b01; pcwritecond = 1; pcsource = 2'b01;
            end
            // 新增：BNE分支执行，zero=0时跳转（和BEQ相反）
            BNEEX: begin
                alusrca = 1; aluop = 2'b01; pcwritecond = 1; pcsource = 2'b01;
            end
            JEX: begin
                pcwrite = 1; pcsource = 2'b10;
            end
            IEX: begin
                alusrca = 1; alusrcb = 2'b10; aluop = 2'b11;
            end
            IWR: begin
                regwrite = 1;
            end
        endcase
    end

    // PC使能：BEQ时zero=1跳转；BNE时zero=0跳转
    assign pcen = pcwrite | (pcwritecond & (op == BNE ? ~zero : zero));
endmodule



