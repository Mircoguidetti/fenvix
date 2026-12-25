module dirty_temp_func(input clk, input [4:0] a, b, c, output logic [5:0] q);
  function automatic logic [2:0] f(input [4:0] x, y); logic [4:0] t; t = x - y; return {&t, |t, ^t}; endfunction
  always_ff @(posedge clk) q <= {f(a, b), f(b, c)};
endmodule
