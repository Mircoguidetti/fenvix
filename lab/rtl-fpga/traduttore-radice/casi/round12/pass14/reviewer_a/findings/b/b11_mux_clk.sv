module t(input clk, input clk2, input s, input [7:0] d, output logic [7:0] q); wire c = s ? clk : clk2; always_ff @(posedge c) q<=q+d; endmodule
