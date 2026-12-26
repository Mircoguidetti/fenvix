
module t1(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] q, q2; function automatic int f(); q = q + 1; return 1; endfunction always_ff @(posedge clk) begin if (c) $write("%d", f()); end always_ff @(posedge clk) q2 <= q2 + c; assign y = q; assign e = q2;
endmodule
