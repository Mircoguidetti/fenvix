
module t66(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; logic [3:0][31:0] f; logic [1:0] p; always_ff @(posedge clk) if (rst) p <= 0; else begin p <= p + 1; f[p] <= {a, a} + p; if (c) f[p][7:0] <= s; if (&n) f <= '0; q <= f[p ^ 2][15:0] + f[n[1:0]][31:16]; end assign y = q; assign e = q;
endmodule
