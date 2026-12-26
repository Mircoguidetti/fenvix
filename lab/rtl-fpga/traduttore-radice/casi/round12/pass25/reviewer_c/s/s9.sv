module top(input clk, input x, input [3:0] d, output logic [7:0] q);
  function logic [7:0] f(input [3:0] d); int n; for (int i = 0; i < 4; i++) if (d[i]) n = n + 1; return n[7:0]; endfunction
  always_ff @(posedge clk) q <= f(d);
endmodule
