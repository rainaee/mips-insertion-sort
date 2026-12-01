`timescale 1ns/1ps
module units_tb;
reg clk=0,reset=1;always #10 clk=~clk;
reg [4:0] keys=0;wire [4:0] stable;
key_debounce dut(clk,reset,keys,stable);
reg [31:0] a,b;reg [2:0] control;wire [31:0] result;wire zero;
alu alu_dut(a,b,control,result,zero);
reg [1:0] aluop;reg [5:0] op,fn;wire [2:0] selected;
alucontrol decode_dut(aluop,fn,op,selected);
initial begin
 a=32'h80000000;b=1;control=7;#1;if(result!==1)$fatal(1,"signed SLT negative overflow");
 a=32'h7fffffff;b=32'hffffffff;#1;if(result!==0)$fatal(1,"signed SLT positive overflow");
 aluop=3;fn=0;op=12;#1;if(selected!==0)$fatal(1,"ANDI decode");
 op=13;#1;if(selected!==1)$fatal(1,"ORI decode");
 op=10;#1;if(selected!==7)$fatal(1,"SLTI decode");
 op=9;#1;if(selected!==2)$fatal(1,"ADDIU decode");
 #100;reset=0;keys=1;
 repeat(999990)@(negedge clk);
 if(stable!==0)$fatal(1,"debounce accepted before 20ms");
 repeat(20)@(negedge clk);
 if(stable!==1)$fatal(1,"debounce failed to accept");
 // Other keys must not postpone independent stable center release.
 keys=0;repeat(999990)@(negedge clk);keys=16;
 repeat(20)@(negedge clk);if(stable[0]!==0)$fatal(1,"independent debounce release");
 $display("PASS units: signed SLT overflow, immediate decode, default 20ms debounce, independent release");$finish;
end
endmodule
