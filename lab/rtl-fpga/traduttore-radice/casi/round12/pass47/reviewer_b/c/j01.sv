// functions without automatic whose result is made in pieces, widths next to 8, 16, 32 and 64 bits
module j01(input logic clk, input logic [63:0] d, input logic [2:0] s, output logic [62:0] y0, output logic [32:0] y1, output logic [30:0] y2, output logic [6:0] y3, output logic [14:0] y4, output logic [64:0] y5);
  function [62:0] f0(input [62:0] x); integer i; for (i = 0; i < 63; i = i + 1) f0[62-i] = x[i]; endfunction
  function [32:0] f1(input [32:0] x); begin f1[31:0] = x[32:1]; f1[32] = x[0]; end endfunction
  function [30:0] f2(input [30:0] x); integer i; for (i = 0; i < 31; i = i + 1) f2[i] = ^(x >> i); endfunction
  function [6:0] f3(input [6:0] x, input [2:0] s); begin f3[6:4] = x[2:0]; f3[3:0] = x[6:3]; f3[s] = x[0]; end endfunction
  function [14:0] f4(input [14:0] x); begin f4[7:0] = x[14:7]; f4[14:8] = x[6:0]; f4 = f4 >> 1; end endfunction
  function [64:0] f5(input [64:0] x); integer i; for (i = 64; i >= 0; i = i - 1) f5[i] = x[64-i] ^ (i > 0 ? x[i-1] : 1'b0); endfunction
  assign y0 = f0(d[62:0]), y1 = f1(d[32:0]), y2 = f2(d[40:10]); always @* y3 = f3(d[6:0], s); always_ff @(posedge clk) begin y4 <= f4(d[14:0]); y5 <= f5({d, s[0]}); end
endmodule
