
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_comb begin x = 0; for (int i = 0; i < 4; i++) begin automatic logic [7:0] t = a + i; x ^= t; end end assign o = x; wire [7:0] y = a ^ 8'(a + 1) ^ 8'(a + 2) ^ 8'(a + 3); assign e = y;
endmodule
