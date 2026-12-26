//C clk=2
module g7(input clk, input [15:0] a, output logic [7:0] y, z, w, u);
 for (genvar i = 0; i < 3; i++) begin : G logic [7:0] v; assign v = a >> i; wire [3:0] t = v[i * 3 +: 4]; end
 assign y = G[0].t, z = G[1].t, w = G[2].t; assign u = G[1].v[6 +: 4];
endmodule
