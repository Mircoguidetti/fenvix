module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_sv(input clk, input signed [7:0] a, input [2:0] n, output logic ok);
  logic signed [7:0] x, y, z; always_comb begin x = a; x >>>= n; y = a; for (int k = 0; k < n; k++) y = {y[7], y[7:1]}; z = a; z /= 3; ok = x == y && z == (a < 0 ? -(-int'(a) / 3) : int'(a) / 3); end
endmodule
