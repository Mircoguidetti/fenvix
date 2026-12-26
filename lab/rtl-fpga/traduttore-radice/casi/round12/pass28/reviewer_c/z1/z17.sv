module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule
















module z17(input clk, input [7:0] a, output [7:0] o); logic d2; logic [3:0] c; always_ff @(posedge clk) d2 <= ~d2; always_ff @(posedge d2) c <= c + 1; logic [7:0] r; always_ff @(posedge clk) r <= {c, a[3:0]}; assign o = r; endmodule



