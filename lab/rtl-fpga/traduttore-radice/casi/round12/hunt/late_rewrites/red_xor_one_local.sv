module red_xor_one_local(input clk, input [7:0] a, b, output logic [3:0] q);
  function automatic logic par(input [31:0] x); return ^x; endfunction
  always_comb begin automatic logic t = a < b; q[0] = par({31'b0, t}); q[1] = ~^{7'b0, t}; q[2] = par(32'(t)); q[3] = &{t}; end
endmodule
