`timescale 1ns/1ps
module fixed_tb;
reg clk=0,reset=1;reg [7:0] sw=0;reg [4:0] btn=0;
wire [7:0] led,seg;wire [3:0] an;
top #(.MEMFILE("../memfile.dat"),.DEBOUNCE_CYCLES(8),.SCAN_CYCLES(8)) dut(clk,reset,sw,btn,led,seg,an);
always #5 clk=~clk;
integer expected[0:255];integer n,i,j,temp,checks=0;
reg [31:0] rom0;reg [7:0] actual;
task fail;input [255:0] message;begin $display("FAIL %s time=%t",message,$time);$fatal(1);end endtask
task restart;begin btn=0;reset=1;#300;reset=0;#5000;if(dut.cpu.dp.rf.RAM[17]!==0) fail("reset/input count");if(dut.mem.display_enable!==0)fail("reset display");end endtask
task press;input [4:0] key;begin btn=key;#5000;btn=0;#5000;end endtask
task enter;input integer value;input integer index;begin sw=value;#5000;if(led!==sw)fail("LED live mirror");press(1);if(dut.cpu.dp.rf.RAM[17]!==index+1)fail("center single entry");end endtask
function [7:0] getbyte;input integer index;begin getbyte=dut.mem.RAM[(4096+index)/4] >> (8*(index%4));end endfunction
function [7:0] glyph;input integer d;begin case(d)
0:glyph=8'hc0;1:glyph=8'hf9;2:glyph=8'ha4;3:glyph=8'hb0;4:glyph=8'h99;
5:glyph=8'h92;6:glyph=8'h82;7:glyph=8'hf8;8:glyph=8'h80;9:glyph=8'h90;
10:glyph=8'hbf;default:glyph=8'hff;endcase end endfunction
task display_check;input integer value;integer mag,k,which,code;reg [3:0] seen;begin
mag=value<0 ? -value : value;seen=0;
for(k=0;k<40;k=k+1) begin
 @(negedge dut.clk_50m);#1;
 case(an) 4'he:which=0;4'hd:which=1;4'hb:which=2;4'h7:which=3;default:fail("scan anode");endcase
 seen[which]=1;
 case(which)
 0:code=mag%10;
 1:code=mag>=10 ? ((mag/10)%10) : 15;
 2:code=mag>=100 ? mag/100 : 15;
 3:code=value<0 ? 10 : 15;
 endcase
 if(seg!==glyph(code))fail("decimal glyph/sign/blank");
end
if(seen!==15)fail("scan missing digit");checks=checks+1;
end endtask
task sort_check;integer timeout;begin
for(i=0;i<n;i=i+1) for(j=i+1;j<n;j=j+1) if(expected[i]>expected[j])begin temp=expected[i];expected[i]=expected[j];expected[j]=temp;end
btn=16;timeout=0;
while(dut.mem.display_enable!==1 && timeout<200000)begin #20;timeout=timeout+1;end
if(timeout==200000)fail("sort timeout");
#5000;btn=0;#5000;
for(i=0;i<n;i=i+1)begin actual=getbyte(i);if($signed(actual)!=expected[i])begin $display("index=%0d actual=%0d expected=%0d",i,$signed(actual),expected[i]);fail("sorted array");end end
if(dut.cpu.dp.rf.RAM[18]!==0)fail("start key advanced first item");
if(dut.mem.RAM[0]!==rom0)fail("ROM modified");
display_check(expected[0]);checks=checks+1;
end endtask
initial begin
#1;rom0=dut.mem.RAM[0];restart;
// Empty start and a short bounce must not record or begin sorting.
press(16);if(dut.mem.display_enable!==0)fail("empty sort");btn=1;#20;btn=0;#5000;
if(dut.cpu.dp.rf.RAM[17]!==0)fail("bounce recorded");
n=8;expected[0]=-128;expected[1]=127;expected[2]=0;expected[3]=-1;expected[4]=10;expected[5]=99;expected[6]=100;expected[7]=9;
for(i=0;i<n;i=i+1)enter(expected[i],i);
// Held center remains a single entry, with live switch mirror.
sw=42;#5000;btn=1;#20000;sw=43;#5000;if(led!==43)fail("LED while held");btn=0;#5000;
expected[8]=42;n=9;if(dut.cpu.dp.rf.RAM[17]!==9)fail("held key repeated");
sort_check;
press(8);if(dut.cpu.dp.rf.RAM[18]!==0)fail("left lower bound");
for(j=1;j<n;j=j+1)begin press(16);if(dut.cpu.dp.rf.RAM[18]!==j)fail("right browse");display_check(expected[j]);end
press(16);if(dut.cpu.dp.rf.RAM[18]!==n-1)fail("right upper bound");
for(j=n-2;j>=0;j=j-1)begin press(8);if(dut.cpu.dp.rf.RAM[18]!==j)fail("left browse");end
restart;n=10;for(i=0;i<n;i=i+1)begin expected[i]=4-i/2;enter(expected[i],i);end sort_check;
restart;n=1;expected[0]=-1;enter(-1,0);sort_check;
restart;n=256;for(i=0;i<n;i=i+1)begin expected[i]=i-128;enter(expected[i],i);end
enter(55,255); // Capacity stays at 256; no write past array.
if(getbyte(256)!==0)fail("capacity overflow write");sort_check;
$display("PASS end-to-end: signed extrema, duplicates, reverse, singleton, empty, capacity, debounce, held keys, LED, browsing, decimal scan; checks=%0d",checks);$finish;
end
initial begin #30000000;fail("global timeout");end
endmodule
