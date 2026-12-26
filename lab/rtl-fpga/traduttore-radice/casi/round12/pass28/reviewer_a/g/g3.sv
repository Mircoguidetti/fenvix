//C clk=2
module sub #(parameter W = 8, S = 0)(input clk, input [15:0] a, output logic [W-1:0] y); always_ff @(posedge clk) begin y <= 0; y[S +: 6] <= a; end endmodule
module g3(input clk, input [15:0] a, output [15:0] y, z, w);
 sub #(8, 0) s0(clk, a, y[7:0]); sub #(8, 4) s1(clk, a, z[7:0]); sub #(12, 4) s2(clk, a, w[11:0]); assign y[15:8] = 0, z[15:8] = 0, w[15:12] = 0;
endmodule
