module t(input clk, input [2:0] sel, input [5:0] n, output logic [63:0] y);
 logic [63:0] b; always_comb begin b=64'd2; y=b**n; end endmodule
