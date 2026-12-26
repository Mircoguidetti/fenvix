module top(input clk, input x, input [3:0] d, output logic [7:0] q);
  function automatic logic [7:0] f(input [3:0] d); int n = 0; for (int i = 0; i < 4; i++) begin int k; k = k + 1; if (d[i]) n = n + k; end return n[7:0]; endfunction
  always_ff @(posedge clk) q <= f(d);
endmodule
