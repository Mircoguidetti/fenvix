module t(input clk, input [7:0] a, output logic [63:0] y,e); enum {A,B,C} st; parameter K=4; always_comb begin y={st,8'h1,a}; e={32'd1,8'h1,a}; end assign st=B; endmodule
