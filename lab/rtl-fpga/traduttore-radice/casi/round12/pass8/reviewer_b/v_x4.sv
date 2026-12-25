module t(input clk, input [7:0] a, b, output logic [142:0] y); logic [127:0] mask; always_comb begin mask = '1; mask[0] = !(a==b); end always_ff @(posedge clk) y <= {mask, 15'h7}; endmodule
