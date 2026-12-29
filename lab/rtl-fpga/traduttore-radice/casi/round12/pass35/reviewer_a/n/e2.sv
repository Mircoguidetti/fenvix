module t(input clk, input [7:0] d, input [2:0] p, output reg [0:7] q, output [0:3] r); always @(posedge clk) begin q[p] <= d[0]; q[0:3] <= d[7:4]; end assign r = q[p +: 4]; endmodule
