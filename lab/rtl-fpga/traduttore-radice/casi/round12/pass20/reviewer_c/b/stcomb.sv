module t_stcomb(input clk, input [7:0] a, output logic [7:0] o);
 always_comb begin : b static logic [7:0] n = 3; o = n + a; end endmodule
