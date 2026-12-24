module recursive_open(input clk, input [2:0] n, input [7:0] d, output reg [7:0] y);
  function automatic [7:0] f(input [2:0] k, input [7:0] x); if (k == 0) return x; else return f(k - 1, x * 3 + 1); endfunction
  always_ff @(posedge clk) y <= f(n, d);
endmodule
