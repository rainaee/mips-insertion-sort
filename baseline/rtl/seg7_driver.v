module seg7_driver(
    input        clk, reset,
    input  [7:0] seg_data, an_data,
    output [7:0] seg,
    output [3:0] an
);
    // Basys3共阳极数码管，低电平点亮
    assign seg = ~seg_data;
    assign an  = ~an_data[3:0];
endmodule
