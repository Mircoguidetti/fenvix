module a2(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t;
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = t ^ x; endfunction
  always @* begin t = a; z = t; y = f(8'h1, 2); t = a + 1; end
endmodule
