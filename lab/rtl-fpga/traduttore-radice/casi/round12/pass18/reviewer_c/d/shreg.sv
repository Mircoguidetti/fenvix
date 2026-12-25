module t(input clk, input a, input [3:0] n, output reg [15:0] s, output o); always_ff @(posedge clk) s <= {s, a}; assign o = s[n]; endmodule
