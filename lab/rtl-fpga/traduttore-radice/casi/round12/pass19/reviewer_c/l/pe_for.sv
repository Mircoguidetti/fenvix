module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
always_comb begin q = d; for (int i = 0; i < w[11:4]; i++) q = q + d; end
endmodule
