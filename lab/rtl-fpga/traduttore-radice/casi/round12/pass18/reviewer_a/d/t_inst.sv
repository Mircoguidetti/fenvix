module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_inst(input clk, input [3:0] a, input [7:0] b, output ok);
  wire [3:0] c, d; sb u[3:0](.a(a), .b(b), .c(c)); sb v[0:3](.a(a), .b(b), .c(d));
  assign ok = c == {a[3]^b[7], a[2]^b[5], a[1]^b[3], a[0]^b[1]} && d == c;
endmodule
