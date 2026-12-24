module r1(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] c);
  function automatic [7:0] f(input [7:0] x, input [1:0] n); if (n != 0) f = f(x, n - 2'd1) + 1; else f = c ^ x; endfunction
  always_ff @(posedge clk) c <= c + a;
  always_ff @(posedge clk iff (f(8'd3,1) > 100)) y <= a;
endmodule
