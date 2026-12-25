module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); logic [7:0] y; always @(a, d) begin y = a; y = y ^ d; end always @(y, p) o = y + p + f; endmodule
