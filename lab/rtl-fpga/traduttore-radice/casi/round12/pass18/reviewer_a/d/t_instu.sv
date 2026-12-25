module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_instu(input clk, input [3:0] a, input [7:0] b, output ok);
  wire c [0:3]; wire [1:0] bb [0:3]; assign bb[0] = b[1:0], bb[1] = b[3:2], bb[2]=b[5:4], bb[3]=b[7:6]; sb u[3:0](.a(a[0]), .b(bb), .c(c));
  assign ok = c[0] == (a[0]^b[1]) && c[3] == (a[0]^b[7]) && c[1] == (a[0]^b[3]);
endmodule
