
module t15(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] r [4]; logic [1:0] p; always_ff @(posedge clk) begin p = n; r[p] <= s; p = p + 1; r[p] <= 1; end logic [7:0] q [4]; always_ff @(posedge clk) begin q[n[1:0]] <= s; q[n[1:0] + 2'd1] <= 1; end assign y = {r[0], r[1]} ^ {r[2], r[3]}; assign e = {q[0], q[1]} ^ {q[2], q[3]};
endmodule
