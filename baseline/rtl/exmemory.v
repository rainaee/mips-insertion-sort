module exmemory #(parameter WIDTH = 8)(
    input               clk, memwrite,
    input  [31:0]       adr, writedata,
    output reg [WIDTH-1:0] memdata,
    // 外设IO接口
    input  [7:0]        sw_in, key_in,
    output reg [7:0]    led_out, seg_data, an_data
);
    reg [31:0] RAM[4095:0]; // 16KB空间 0x0000~0x3FFF
    wire [31:0] word;
    integer i;  // 变量声明移到模块级，放在initial块外面

    // 初始化程序机器码
    initial begin
        for(i=0; i<4096; i=i+1) RAM[i] = 0;
        $readmemh("D:/mips_project/mip_insert_sort/mip_insert_sort.sim/sim_1/behav/xsim/memfile.dat", RAM);
    end

    assign word = RAM[adr[13:2]]; // 按字寻址

    // 读逻辑：内存 + 外设统一编址
    always @(*) begin
        if(adr[15:12] == 4'hf) begin // 外设区 0xF000~0xFFFF
            case(adr[3:0])
                4'h0:  memdata = led_out;    // 0xFFF0 LED输出
                4'h4:  memdata = key_in;     // 0xFFF4 按键输入
                4'hc:  memdata = sw_in;      // 0xFFFC 拨码输入
                default: memdata = 0;
            endcase
        end else begin // 内存区 小端模式
            case(adr[1:0])
                2'b00: memdata = word[7:0];
                2'b01: memdata = word[15:8];
                2'b10: memdata = word[23:16];
                2'b11: memdata = word[31:24];
            endcase
        end
    end

    // 写逻辑
    always @(posedge clk) begin
        if(memwrite) begin
            if(adr[15:12] == 4'hf) begin // 写外设
                case(adr[3:0])
                    4'h0: led_out  <= writedata[7:0];
                    4'h8: seg_data <= writedata[7:0];
                    4'h9: an_data  <= writedata[7:0];
                endcase
            end else begin // 写内存 小端模式
                case(adr[1:0])
                    2'b00: RAM[adr[13:2]][7:0]   <= writedata;
                    2'b01: RAM[adr[13:2]][15:8]  <= writedata;
                    2'b10: RAM[adr[13:2]][23:16] <= writedata;
                    2'b11: RAM[adr[13:2]][31:24] <= writedata;
                endcase
            end
        end
    end
endmodule

