module key_debounce(
    input        clk, reset,
    input  [4:0] key_in,
    output reg [4:0] key_out
);
    reg [19:0] cnt;
    reg [4:0] key_sync1, key_sync2;

    // 两级同步消除亚稳态
    always @(posedge clk) begin
        if(reset) begin
            key_sync1 <= 0;
            key_sync2 <= 0;
        end else begin
            key_sync1 <= key_in;
            key_sync2 <= key_sync1;
        end
    end

    // 20ms消抖计数 50MHz时钟
    always @(posedge clk) begin
        if(reset) begin
            cnt <= 0;
            key_out <= 0;
        end else if(key_sync1 != key_sync2) begin
            cnt <= 0;
        end else if(cnt < 20'd99) begin
            cnt <= cnt + 1;
        end else begin
            key_out <= key_sync2;
        end
    end
endmodule
