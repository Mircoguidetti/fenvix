module se_mux(input clk, input [3:0] a, input c, output logic [7:0] n, q);
  logic [7:0] k;
  function automatic [7:0] f(input [7:0] x); k = k + x; return k; endfunction
  always_ff @(posedge clk) begin q <= c ? f(1) : f(3); n <= k; end
endmodule
