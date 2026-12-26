
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [255:0] x; always_comb begin x = 0; x[a[7:0] -: 8] = b; end assign o = x[31:0] ^ x[63:32]; logic [255:0] y; always_comb begin y = 0; for (int i = 0; i < 256; i++) if (i <= a && i + 8 > a) y[i] = b[7 - (a - i)]; end assign e = y[31:0] ^ y[63:32];
endmodule
