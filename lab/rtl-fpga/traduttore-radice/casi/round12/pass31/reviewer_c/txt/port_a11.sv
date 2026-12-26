//C clk=2
module c1(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); logic [3:0] m = e; assign q = m; endmodule
module t(input clk, output [3:0] y, w); logic [3:0] z = 2; always_ff @(posedge clk) z <= z + 1; c1 u0(clk, z, y); c1 u1(clk, , w); endmodule
