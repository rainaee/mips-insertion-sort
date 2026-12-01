module alucontrol(input [1:0] aluop,input [5:0] funct,op,output reg [2:0] alucont);
always @* begin
 case(aluop)
 0: alucont=2;
 1: alucont=6;
 3: case(op)
  6'h0c: alucont=0;
  6'h0d: alucont=1;
  6'h0a: alucont=7;
  default: alucont=2;
 endcase
 default: case(funct)
  6'h20: alucont=2; 6'h22: alucont=6;
  6'h24: alucont=0; 6'h25: alucont=1; 6'h2a: alucont=7;
  default: alucont=2;
 endcase
 endcase
end
endmodule
