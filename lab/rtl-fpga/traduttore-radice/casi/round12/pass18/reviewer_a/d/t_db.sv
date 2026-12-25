module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_db(input clk, input [7:0] a, output logic ok);
  int i, n; always_comb begin i = 0; n = 0; do begin if (a[i]) n++; i++; end while (i < 8); ok = n == $countones(a) && $onehot(a) == (n == 1) && $onehot0(a) == (n < 2); end
endmodule
