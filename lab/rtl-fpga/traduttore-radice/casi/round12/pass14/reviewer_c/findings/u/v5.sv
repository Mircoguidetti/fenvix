module v5(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] q; int i; initial q <= 3; always_ff @(posedge clk) foreach (q[j]) if (a[j]) q[j] <= b[j]; assign o = q; endmodule
