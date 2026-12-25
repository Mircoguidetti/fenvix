module s(output [7:0] o); wire [7:0] v = 8'h4; wire [7:0] u = v + 1; assign o = u; endmodule
module t(input clk, input [7:0] d, output logic [7:0] q); wire [7:0] o; s s1(o); initial q = s1.u; always_ff @(posedge clk) q <= q+d+o; endmodule
