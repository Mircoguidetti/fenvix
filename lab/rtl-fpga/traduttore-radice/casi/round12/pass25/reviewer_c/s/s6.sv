module top(input clk, input x, input [7:0] d, output logic [7:0] q);
  function automatic logic [7:0] f(input x, input [7:0] d); static logic [7:0] t = 3; t = t + d; return t; endfunction
  always_ff @(posedge clk) if (x) q <= f(x, d);
endmodule
