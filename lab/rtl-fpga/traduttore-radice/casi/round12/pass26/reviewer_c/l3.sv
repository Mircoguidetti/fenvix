module l3(input clk, we, input [7:0] a, b, output logic [7:0] q, r, s);
struct packed {logic v; logic [6:0] d;} x, y = 8'h85; always_latch if (!clk) begin x.v = we; if (we) x.d = a[6:0]; end
always_ff @(posedge clk) y <= x; assign q = x, r = y; wire gc = clk & x.v; always_ff @(posedge gc) s <= s + b;
endmodule
