
module t37(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] r [16]; logic [7:0] q [16]; always_ff @(posedge clk) begin for (int j = 15; j > 0; j--) r[j] <= r[j-1]; r[0] <= s; end always_ff @(posedge clk) begin q[1:15] <= q[0:14]; q[0] <= s; end assign y = {r[15], r[7]}; assign e = {q[15], q[7]};
endmodule
