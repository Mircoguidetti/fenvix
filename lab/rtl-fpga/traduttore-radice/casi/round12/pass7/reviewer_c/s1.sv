interface cfg; logic [7:0] k; function automatic logic [7:0] bump(input logic [7:0] x); /* verilator no_inline_task */ k = k + 1; return k ^ x; endfunction endinterface
module s1(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  cfg c(); logic [7:0] m[2];
  always_comb begin c.k = a; m = '{c.k + c.bump(8'h1), c.bump(a) - c.k}; y = m[0]; z = m[1] ^ c.k; end
endmodule
