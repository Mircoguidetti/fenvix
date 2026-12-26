
module t68(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; logic g; assign g = clk & c; logic [7:0] x, z; always_ff @(posedge g or posedge rst) if (rst) x <= 0; else x <= x + 1; always_ff @(posedge clk) z <= x; assign y = {x, z}; assign e = {x, z};
endmodule
