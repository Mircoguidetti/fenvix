module s6(input clk, input [7:0] d, output logic [7:0] y);
  function automatic [7:0] g(input [7:0] x); g = 0; for (int i = 0; i < 2; i++) begin if (x[i]) continue; g[i] = x[7]; if (x[7]) return 8'hfe; end endfunction
  assign y = g(d);
endmodule
