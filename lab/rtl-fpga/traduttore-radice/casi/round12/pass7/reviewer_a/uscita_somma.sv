// the result written before and after the call
module t(input clk, input [7:0] a, output logic [7:0] y);
  function automatic logic [7:0] f(input logic [1:0] n, input logic [7:0] x);
    f = x + 8'(n);
    if (n != 0) f = f + (f(n - 2'd1, x ^ 8'h5a) ^ 8'h33);
  endfunction
  always_ff @(posedge clk) y <= f(2'd3, a);
endmodule
