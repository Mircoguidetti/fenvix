// m3 ifdef elsif
`define B
`ifdef A
`define V 1
`elsif B
`define V 2
`else
`define V 3
`endif
module t(input [7:0] a, output [31:0] g, h); assign g = a + `V; assign h = a + 2; endmodule
