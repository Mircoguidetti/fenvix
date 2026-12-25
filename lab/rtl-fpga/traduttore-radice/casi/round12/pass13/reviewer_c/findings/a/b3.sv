module b3(input clk, input [3:0] a, b, output logic [3:0] y, z);
  function [3:0] f(input [3:0] x, input e); reg [3:0] t; begin t=0; if (e) begin t = x + 1; end f = t; end endfunction
  always @* begin y = 0; if (a[0]) y = f(a, b[1]); end
  always @* begin z = 3; if (b[0]) z = f(b, a[1]); end
endmodule
