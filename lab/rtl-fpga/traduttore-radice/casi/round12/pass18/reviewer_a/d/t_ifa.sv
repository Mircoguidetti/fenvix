module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_ifa(input clk, input [15:0] a, output logic ok);
  bi #(8) i[0:1](clk); for (genvar g = 0; g < 2; g++) begin : k pr p(i[g], a[g*8 +: 8], 1'b1); co q(i[g], a[g]); end assign ok = {i[1].d, i[0].d} == a && {i[1].r, i[0].r} == a[1:0];
endmodule
