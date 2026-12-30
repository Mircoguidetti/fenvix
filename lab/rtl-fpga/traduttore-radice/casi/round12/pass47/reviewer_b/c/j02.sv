// shifts to the right of things written in pieces by static functions; 63, 64, 95 bits, moved and read again at a place that changes
module j02(input logic clk, input logic [94:0] d, input logic [6:0] s, output logic [31:0] a, output logic [94:0] b, output logic o, output logic [62:0] c);
  function [62:0] g(input [62:0] x, input [6:0] s); integer i; begin for (i = 0; i < 63; i = i + 3) g[i +: 3] = {x[i], x[i+1], x[i+2]}; end endfunction
  function [94:0] h(input [94:0] x); integer i; for (i = 0; i < 95; i = i + 5) h[94-i -: 5] = x[i +: 5]; endfunction
  wire [62:0] t = g(d[62:0], s); assign a = 32'(t >> 32) + 32'(t >>> 40), o = t[62] ^ t[s[5:0]]; assign b = h(d) >> s, c = {<<{t}};
endmodule
