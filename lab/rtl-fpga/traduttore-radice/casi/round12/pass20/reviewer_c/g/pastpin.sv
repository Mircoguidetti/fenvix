module c(input [3:0] x, input [7:0] a, output [7:0] y); assign y = a + x; endmodule
module t_pastpin(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] k = 8'ha5; for (genvar i=0;i<2;i++) begin : g wire [7:0] z; c u(k[i*6 +: 4], a, z); end assign o = g[0].z ^ g[1].z; endmodule
