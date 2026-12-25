module se_case_calls(input clk, input [2:0] a, output logic [7:0] n, q);
  logic [7:0] k;
  function automatic [2:0] f(input [2:0] x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin case (a) f(1): q <= 1; f(2), f(3): q <= 2; f(a): q <= 3; default: q <= 4; endcase n <= k; end
endmodule
