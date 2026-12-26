
module t67(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; logic ck2, ck3; always_ff @(posedge clk) ck2 <= ~ck2; always_ff @(posedge ck2) ck3 <= ~ck3; logic [7:0] x, z; always_ff @(posedge ck3) x <= x + a[7:0]; always_ff @(negedge ck2) z <= x; assign y = {x, z}; assign e = {x, z};
endmodule
