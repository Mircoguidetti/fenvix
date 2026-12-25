module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_q(input clk, input a, output ok);
  logic [2:0][0:7] m [4:7][3:1];
  assign ok = $bits(m) == 24*12 && $left(m) == 4 && $right(m,2) == 1 && $size(m,3) == 3 && $high(m,4) == 7 && $increment(m) == -1 && $increment(m,2) == 1 && $dimensions(m) == 4 && $unpacked_dimensions(m) == 2 && $low(m,1) == 4;
endmodule
