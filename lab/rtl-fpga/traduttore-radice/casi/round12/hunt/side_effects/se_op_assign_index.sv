module se_op_assign_index(input clk, input [7:0] d, output logic [7:0] q, r);
  logic [7:0] m [0:3]; logic [1:0] p;
  function automatic [1:0] nxt(); p = p + 1; return p; endfunction
  always_ff @(posedge clk) begin m[nxt()] += d; q <= m[p]; r <= {6'b0, p}; end
endmodule
