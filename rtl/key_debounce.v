module key_debounce #(parameter integer STABLE_CYCLES=1000000)(
input clk,reset,input [4:0] key_in,output reg [4:0] key_out);
reg [4:0] sync1,sync2;
reg [31:0] count[0:4]; integer i;
always @(posedge clk) begin
 if(reset) begin sync1<=0;sync2<=0;key_out<=0; for(i=0;i<5;i=i+1) count[i]<=0; end
 else begin
 sync1<=key_in; sync2<=sync1;
 for(i=0;i<5;i=i+1) begin
 if(sync2[i]==key_out[i]) count[i]<=0;
 else if(count[i]>=STABLE_CYCLES-1) begin key_out[i]<=sync2[i];count[i]<=0; end
 else count[i]<=count[i]+1;
 end
 end
end
endmodule
