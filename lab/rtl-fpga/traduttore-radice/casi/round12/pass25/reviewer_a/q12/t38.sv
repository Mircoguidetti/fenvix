
module t38(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] r [4], q [4]; always_ff @(posedge clk) begin r <= '{s, r[0], r[1], r[2]}; end always_ff @(posedge clk) begin q[1:3] <= q[0:2]; q[0] <= s; end assign y = {r[3], r[1]}; assign e = {q[3], q[1]};
endmodule
