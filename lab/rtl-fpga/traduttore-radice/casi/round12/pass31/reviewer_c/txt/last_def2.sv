module c(input clk, input logic [3:0] e = 4'd9, output logic [3:0] o); logic [3:0] q = e; always_ff @(posedge clk) q <= q + 1; assign o = q; endmodule
module t(input clk, output [3:0] y); c u(clk, 4'd2, y); endmodule
