module t(input clk, input [10:0] a, b, output logic y1, y2, y3, y4, output logic [4:0] y5, output logic [31:0] y6);
  function [10:0] f3(input [10:0] x); begin if (x[0]) f3 = x + 1; else begin f3[10:4] = x[6:0]; f3[3:0] = x[7:4]; end end endfunction
  function [10:0] g(input [10:0] x); integer i; begin if (x[10]) g = ~x; else for (i = 0; i < 11; i = i + 1) g[i] = ^(x >> i); end endfunction
  function [4:0] h(input [10:0] x); reg [4:0] t; begin if (x[1]) t = x; else begin t[4:3] = x[1:0]; t[2:0] = x[5:3]; end h = t; end endfunction
  function [4:0] h2(input [10:0] x); begin h2[4:3] = x[1:0]; h2[2:0] = x[5:3]; if (x[1]) h2 = x; end endfunction
  function [4:0] h3(input [10:0] x); begin {h3[4:3], h3[2:0]} = x[7:3]; if (x[1]) h3 = h3 + 1; end endfunction
  assign y1 = f3(a) > f3(b); assign y2 = g(a) == g(b); assign y3 = h(a) < b[4:0]; assign y4 = ~h2(a) == h2(b); assign y5 = h3(a) >> 1; assign y6 = -h3(b);
endmodule
