module t_s3(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); always_comb begin v = 0; v[i*8 +: 8] = d; end endmodule
