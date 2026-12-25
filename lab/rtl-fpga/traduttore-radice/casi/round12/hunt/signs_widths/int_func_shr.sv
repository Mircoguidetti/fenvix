module int_func_shr(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3];
  function automatic [31:0] half(input [31:0] x); return x >> 1; endfunction
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = half(32'(m[0]) - 32'(m[1]));
endmodule
