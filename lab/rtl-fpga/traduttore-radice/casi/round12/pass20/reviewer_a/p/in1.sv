
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4]; logic [1:0] i; always_comb begin i = a[1:0]; m = '{a, b, s, q}; m[i++]++; m[i] += 3; m[i--] ^= 8'h55; o = {m[0], m[1], m[2], m[3]}; end logic [7:0] n [4]; wire [1:0] k = a[1:0] + 1; always_comb begin n = '{a, b, s, q}; n[a[1:0]] = n[a[1:0]] + 1; n[k] = (n[k] + 3) ^ 8'h55; end assign e = {n[0], n[1], n[2], n[3]};
endmodule
