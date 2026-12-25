module t(input clk, clk_b, input [3:0] d, input s, output logic [3:0] o); wire c = s ? clk : clk_b; always @(posedge c) o <= d; endmodule
