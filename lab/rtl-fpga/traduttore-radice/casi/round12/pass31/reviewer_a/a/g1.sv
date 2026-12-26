// functions non automatic, result written in ways
module t(input clk, input [7:0] a, b, output logic [7:0] y1, y2, y3, y4, output logic [2:0] y5, output logic [99:0] y6);
  function [7:0] f1(input [7:0] x); begin f1 = x; f1[3] = x[0]; end endfunction
  function [7:0] f2(input [7:0] x); integer i; begin f2 = 0; for (i = 0; i < 8; i = i + 1) f2[7 - i] = x[i]; end endfunction
  function [7:0] f3(input [7:0] x); begin if (x[0]) f3 = x + 1; else begin f3[7:4] = x[3:0]; f3[3:0] = x[7:4]; end end endfunction
  function [7:0] f4(input [7:0] x); begin f4 = x; if (x[7]) f4 = f4 ^ 8'h1b; f4 = {f4[6:0], 1'b0}; end endfunction
  function [2:0] f5(input [7:0] x); begin casez (x) 8'b1???????: f5 = 7; 8'b01??????: f5 = 6; default: begin f5[2] = 0; f5[1:0] = x[1:0]; end endcase end endfunction
  function [99:0] f6(input [7:0] x); begin f6 = {12{x}}; f6[99:96] = x[3:0]; end endfunction
  assign y1 = f1(a) ^ f1(b); assign y2 = f2(a); assign y3 = f3(a) + f3(b); assign y4 = f4(a); assign y5 = f5(a); assign y6 = f6(b);
endmodule
