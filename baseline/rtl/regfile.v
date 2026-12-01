module regfile #(parameter WIDTH = 32, REGBITS = 5)(
    input                clk, regwrite,
    input  [REGBITS-1:0] ra1, ra2, wa,
    input  [WIDTH-1:0]   wd,
    output [WIDTH-1:0]   rd1, rd2
);
    reg [WIDTH-1:0] RAM[(1<<REGBITS)-1 : 0];

    always @(posedge clk) begin
        if(regwrite) RAM[wa] <= wd;
    end

    assign rd1 = (ra1 != 0) ? RAM[ra1] : 0;
    assign rd2 = (ra2 != 0) ? RAM[ra2] : 0;
endmodule
