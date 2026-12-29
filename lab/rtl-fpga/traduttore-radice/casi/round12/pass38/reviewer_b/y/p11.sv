module p11(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
struct packed {logic v; logic [7:0] d;} s; always_ff @(posedge clk) if (rst) s <= '0; else begin s.v <= v; if (v) s.d <= 32'(x) * y == 32'h9c41 ? a : s.d + 1; end assign q = s.d; assign r = s;
endmodule
