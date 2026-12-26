module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule















module z16(input clk, en, input [7:0] a, output [7:0] o); logic e; always_latch if (!clk) e = en; wire g = clk & e; logic [7:0] q; always_ff @(posedge g) q <= a; logic [7:0] r; always_ff @(posedge clk) r <= q; assign o = r; endmodule




