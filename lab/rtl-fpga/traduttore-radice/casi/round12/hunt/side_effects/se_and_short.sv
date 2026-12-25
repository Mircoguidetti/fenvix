module se_and_short(input clk, input [3:0] a, input c, output logic [7:0] n, output logic q);
  logic [7:0] k;
  function automatic logic f(input logic x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin q <= c && f(a[0]) && f(a[1]); n <= k; end
endmodule
