module se_order_args(input clk, input [7:0] a, output logic [7:0] q, r);
  logic [7:0] k;
  function automatic [7:0] f(input [7:0] x); k = k ^ x; return k; endfunction
  always_ff @(posedge clk) begin q <= f(a) - f(a + 1); r <= k - f(3); end
endmodule
