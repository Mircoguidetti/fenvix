module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_un(input clk, input [31:0] a, output ok);
  typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic [15:0] h; logic signed [15:0] l;} s;} U; U u, v;
  always_comb begin u.w = a; v = u; v.b[2] = ~a[7:0]; v.s.l = u.s.l >>> 4; end assign ok = v.w == {a[31:24], ~a[7:0], {4{a[15]}}, a[15:4]};
endmodule
