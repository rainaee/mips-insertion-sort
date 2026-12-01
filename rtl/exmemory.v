module exmemory #(parameter WIDTH=8, parameter MEMFILE="memfile.dat")(
input clk,reset,memwrite,input [31:0] adr,writedata,output reg [WIDTH-1:0] memdata,
input [7:0] sw_in,key_in,output reg [7:0] led_out,seg_data,an_data,
output reg [7:0] display_value,output reg display_enable);
reg [31:0] RAM[0:4095]; integer i;
wire io = adr[31:16]==16'hffff || adr[31:16]==0;
wire isio = io && adr[15:4]==12'hfff;
initial begin
 for(i=0;i<4096;i=i+1) RAM[i]=0;
 $readmemh(MEMFILE,RAM);
end
always @* begin
 memdata=0;
 if(isio) case(adr[3:0])
 0:memdata=led_out; 4:memdata=key_in; 12:memdata=sw_in;
 default:memdata=0;
 endcase
 else if(adr<32'h4000) memdata=RAM[adr[13:2]] >> (8*adr[1:0]);
end
always @(posedge clk) begin
 if(reset) begin led_out<=0;seg_data<=0;an_data<=0;display_value<=0;display_enable<=0;end
 else if(memwrite) begin
 if(isio) case(adr[3:0])
 0:led_out<=writedata[7:0]; 8:seg_data<=writedata[7:0];9:an_data<=writedata[7:0];
 10:display_value<=writedata[7:0];11:display_enable<=writedata[0];
 endcase
 // Program ROM is protected. Array RAM starts at 0x1000.
 else if(adr>=32'h1000 && adr<32'h4000)
 case(adr[1:0])
 0:RAM[adr[13:2]][7:0]<=writedata[7:0];1:RAM[adr[13:2]][15:8]<=writedata[7:0];
 2:RAM[adr[13:2]][23:16]<=writedata[7:0];3:RAM[adr[13:2]][31:24]<=writedata[7:0];
 endcase
 end
end
endmodule
