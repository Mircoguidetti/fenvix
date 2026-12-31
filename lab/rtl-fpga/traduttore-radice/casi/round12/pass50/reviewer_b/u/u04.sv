module u04(input logic clk, input logic [8:0] a, output logic [7:0] y);
  function automatic logic [7:0] f(input logic [8:0] v); int k; f = 0; k = 0; for (int i = 0; i < 3; i++) begin f[k] = v[i]; k = k + 4; end endfunction
  always_ff @(posedge clk) y <= f(a);
endmodule
