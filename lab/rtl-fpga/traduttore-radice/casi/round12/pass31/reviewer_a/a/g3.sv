module t(input clk, input [10:0] a, b, output logic [10:0] y1, y2, y4, output logic [4:0] y3, y5);
  function [10:0] f1(input [10:0] x); begin f1 = x; f1[3] = x[0]; end endfunction
  function [10:0] f3(input [10:0] x); begin if (x[0]) f3 = x + 1; else begin f3[10:4] = x[6:0]; f3[3:0] = x[7:4]; end end endfunction
  function [4:0] f5(input [10:0] x); begin case (x[2:0]) 0: f5 = 3; 1: f5 = x[6:2]; default: begin f5[4] = x[10]; f5[3:0] = ~x[3:0]; end endcase end endfunction
  function [10:0] g(input [10:0] x); integer i; begin if (x[10]) g = ~x; else for (i = 0; i < 11; i = i + 1) g[i] = ^(x >> i); end endfunction
  function [4:0] h(input [10:0] x); reg [4:0] t; begin if (x[1]) t = x; else begin t[4:3] = x[1:0]; t[2:0] = x[5:3]; end h = t; end endfunction
  assign y1 = f1(a); assign y2 = f3(a) + f3(b); assign y3 = f5(a); assign y4 = g(b); assign y5 = h(a) + h(b);
endmodule
