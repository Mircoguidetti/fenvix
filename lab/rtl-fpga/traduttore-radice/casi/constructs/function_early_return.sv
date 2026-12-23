module function_early_return(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [7:0] f(input [7:0] x); if (x > 100) return 5; f = x; if (x[0]) return f + 1; f = 3; endfunction always @(posedge clk) q <= f(d);
endmodule

