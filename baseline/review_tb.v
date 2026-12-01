`timescale 1ns/1ps
module review_tb;
reg clk=0, reset=1;
reg [7:0] sw=8'hfd;
reg [4:0] btn=0;
wire [7:0] led,seg;
wire [3:0] an;
top dut(clk,reset,sw,btn,led,seg,an);
always #5 clk=~clk;
integer decoded=0;
initial begin
 if ($test$plusargs("load")) begin
  #1; $readmemh("memfile.dat",dut.mem.RAM);
 end
 #199; reset=0;
 #30000; btn=1;
 #30000; btn=0;
 #30000; btn=16;
 #30000; btn=0;
 #30000;
 $display("FINAL led=%h seg=%h an=%h count=%h pc=%h",led,seg,an,dut.cpu.dp.rf.RAM[17],dut.cpu.dp.pc);
 $finish;
end
always @(negedge dut.clk_50m) begin
 if (!dut.sys_rst) begin
 if(dut.cpu.cont.state==4) begin
 decoded=decoded+1;
 if(decoded<100) $display("EXEC pc=%h instr=%h s0=%h s1=%h",dut.cpu.dp.pc-4,dut.cpu.instr,dut.cpu.dp.rf.RAM[16],dut.cpu.dp.rf.RAM[17]);
 end
 if(dut.memwrite) $display("STORE adr=%h data=%h",dut.adr,dut.writedata);
 end
end
endmodule
