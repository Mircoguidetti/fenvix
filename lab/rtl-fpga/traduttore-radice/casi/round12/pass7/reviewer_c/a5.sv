interface cfg; logic [7:0] k; function automatic logic [7:0] get(input logic [7:0] x); /* verilator no_inline_task */ return k ^ x; endfunction endinterface
module a5(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  cfg c();
  always_comb begin y = c.get(8'h1); c.k = a; z = c.k; end
endmodule
