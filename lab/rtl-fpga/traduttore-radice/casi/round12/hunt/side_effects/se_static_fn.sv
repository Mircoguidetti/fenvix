module se_static_fn(input clk, input [7:0] a, output logic [7:0] q, r);
  function static [7:0] acc(input [7:0] x); logic [7:0] s; s = s + x; return s; endfunction
  always_ff @(posedge clk) begin q <= acc(a); r <= acc(1); end
endmodule
