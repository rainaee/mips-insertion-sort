module seg7_driver #(parameter integer SCAN_CYCLES=50000)(
input clk,reset,input [7:0] seg_data,an_data,display_value,input display_enable,
output reg [7:0] seg,output reg [3:0] an);
reg [31:0] count;reg [1:0] digit;
reg [7:0] magnitude;reg [3:0] code;
// Pins: seg[0]=CA ... seg[6]=CG, seg[7]=DP; active low.
function [7:0] glyph;input [3:0] n;begin case(n)
0:glyph=8'hc0;1:glyph=8'hf9;2:glyph=8'ha4;3:glyph=8'hb0;
4:glyph=8'h99;5:glyph=8'h92;6:glyph=8'h82;7:glyph=8'hf8;
8:glyph=8'h80;9:glyph=8'h90;10:glyph=8'hbf;default:glyph=8'hff;
endcase end endfunction
always @(posedge clk) begin
 if(reset) begin count<=0;digit<=0;end
 else if(count>=SCAN_CYCLES-1) begin count<=0;digit<=digit+1'b1;end
 else count<=count+1;
end
always @* begin
 magnitude=display_value[7] ? (~display_value+8'd1) : display_value;
 code=15;
 case(digit)
 0:code=magnitude%10;
 1:if(magnitude>=10) code=(magnitude/10)%10;
 2:if(magnitude>=100) code=magnitude/100;
 3:if(display_value[7]) code=10;
 endcase
 if(display_enable) begin seg=glyph(code);an=~(4'b0001<<digit);end
 else begin seg=~seg_data;an=~an_data[3:0];end
 if(reset) begin seg=8'hff;an=4'hf;end
end
endmodule
