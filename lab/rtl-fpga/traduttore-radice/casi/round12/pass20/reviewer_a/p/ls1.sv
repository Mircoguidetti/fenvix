
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] x, input [2:0] n); f = x; for (int i = 0; i < n; i++) f = {f[6:0], f[7] ^ f[3]}; endfunction assign o = f(a, b); logic [7:0] z; always_comb begin z = a; for (int i = 0; i < 7; i++) if (i < b[2:0]) z = {z[6:0], z[7] ^ z[3]}; end assign e = z;
endmodule
