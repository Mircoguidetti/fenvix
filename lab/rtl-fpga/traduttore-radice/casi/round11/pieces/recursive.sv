module recursive(input clk, input [7:0] d, output reg [7:0] y, output [7:0] z);
  function automatic [7:0] f(input [2:0] k, input [7:0] x); if (k == 0) return x; else return f(k - 1, x * 3 + 1); endfunction
  function automatic void two(input [7:0] x, output [7:0] a, inout [7:0] b); /* verilator no_inline_task */ a = x + b; b = a ^ x; endfunction
  logic [7:0] p, q; always_comb begin q = d; two(d, p, q); end
  always_ff @(posedge clk) y <= f(5, d); assign z = p ^ q;
endmodule
