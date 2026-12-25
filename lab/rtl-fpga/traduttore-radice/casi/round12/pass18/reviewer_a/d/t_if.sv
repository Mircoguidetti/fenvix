module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_if(input clk, input [7:0] a, input b, c, output logic ok);
  bi #(8) i(clk); pr p(i.m, a, b); co q(i.s, c); logic [7:0] g, h; always_ff @(posedge clk) if (i.hs()) g <= i.d; always_ff @(posedge clk) if (b & c) h <= a; assign ok = g == h;
endmodule
module pr(bi.m m, input [7:0] a, input b); assign m.d = a; assign m.v = b; endmodule
module co(bi.s s, input c); assign s.r = c; endmodule
