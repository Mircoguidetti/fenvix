module e2 (input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
  function [7:0] f(input [7:0] x); int k = 0; for (int i = 0; i < 8; i++) if (x[i]) k = k + 1; f = k; endfunction
  task tk(input [7:0] x, output [7:0] y); logic [7:0] m; m = m + x; y = m; endtask
  always_ff @(posedge clk) q <= f(a);
  always_ff @(posedge clk) begin logic [7:0] y; tk(a, y); r <= y; end
endmodule
