module alu #(parameter WIDTH = 32)(
    input  [WIDTH-1:0] a, b,
    input  [2:0]       alucont,
    output reg [WIDTH-1:0] result,
    output             zero
);
    wire [WIDTH-1:0] b2, sum, slt;

    assign b2 = alucont[2] ? ~b : b;
    assign sum = a + b2 + alucont[2];
    assign slt = {{(WIDTH-1){1'b0}}, ($signed(a) < $signed(b))};

    always @(*) begin
        case(alucont[1:0])
            2'b00: result = a & b;
            2'b01: result = a | b;
            2'b10: result = sum;
            2'b11: result = slt;
        endcase
    end

    assign zero = (result == 0);
endmodule
