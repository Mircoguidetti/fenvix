module se_var_then_call(input clk, input [7:0] a, output logic [15:0] q);
  logic [7:0] k;
  function automatic [7:0] f(input [7:0] x); k = k + x; return x; endfunction
  always_ff @(posedge clk) q <= {k, f(a)} + {8'b0, k};
endmodule
