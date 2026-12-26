module t(input clk, input [7:0] a, b, output logic [7:0] y1, y2, y3, y4);
  function [7:0] f2(input [7:0] x); integer i; begin f2 = x; for (i = 0; i < 4; i = i + 1) if (x[i]) f2[i] = ~f2[i + 4]; end endfunction
  function [7:0] f4(input [7:0] x); reg [7:0] t; begin t = x; t[0] = x[1]; f4 = t + 1; end endfunction
  task tk(input [7:0] x, output [7:0] o); begin o = x; o[2] = x[3]; end endtask
  function [7:0] f7(input [7:0] x, input m); begin if (m) f7 = x; else f7 = {x[3:0], x[7:4]}; f7[0] = f7[0] ^ m; end endfunction
  always_comb begin y1 = f2(a); y2 = f4(b); tk(a ^ b, y3); y4 = f7(a, b[0]); end
endmodule
