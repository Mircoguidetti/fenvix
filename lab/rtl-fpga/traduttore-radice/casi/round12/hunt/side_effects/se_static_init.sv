module se_static_init(input clk, input [7:0] a, output logic [7:0] q);
  function automatic [7:0] acc(input [7:0] x); static logic [7:0] s = 7; s = s + x; return s; endfunction
  always_ff @(posedge clk) q <= acc(a) ^ acc(a);
endmodule
