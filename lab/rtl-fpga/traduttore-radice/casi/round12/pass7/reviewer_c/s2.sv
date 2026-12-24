interface cfg; logic [7:0] k; function automatic logic [7:0] bump(input logic [7:0] x); /* verilator no_inline_task */ k = k + 1; return k ^ x; endfunction endinterface
module s2(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  cfg c();
  always_comb begin c.k = a; y = c.k + c.bump(8'h1); z = c.k; end
endmodule
