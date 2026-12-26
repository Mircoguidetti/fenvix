
module t39(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] r [4], q [4]; always_ff @(posedge clk) if (c) r <= '{default: 5}; else r[n[1:0]] <= s; always_ff @(posedge clk) if (c) for (int j = 0; j < 4; j++) q[j] <= 5; else q[n[1:0]] <= s; assign y = {r[3], r[1]}; assign e = {q[3], q[1]};
endmodule
