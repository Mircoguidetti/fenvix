module se_implies(input clk, input a, c, output logic [7:0] n, output logic q, r);
  logic [7:0] k;
  function automatic logic f(input logic x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin q <= c -> f(a); r <= c <-> f(a); n <= k; end
endmodule
