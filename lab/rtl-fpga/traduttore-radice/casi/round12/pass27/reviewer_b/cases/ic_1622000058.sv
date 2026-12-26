//N
// giro8/a/bd/m08_alw_const_lhs_idx.sv m08_alw_const_lhs_idx
module case_1622000058(input ck_m, input clk, input [1:0] a, output reg [3:0] q); reg [3:0] y; always @* begin y = 4'd0; y[a] = 1'b1; end always @(negedge ck_m) q <= y; endmodule

