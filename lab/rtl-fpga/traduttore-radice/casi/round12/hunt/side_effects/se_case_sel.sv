module se_case_sel(input clk, input [2:0] a, output logic [7:0] n, q);
  logic [7:0] k;
  function automatic [2:0] f(input [2:0] x); k = k + 1; return x ^ k[2:0]; endfunction
  always_ff @(posedge clk) begin case (f(a)) 0: q <= 1; 1, 2: q <= 2; 3'd5: q <= k; default: q <= 4; endcase n <= k; end
endmodule
