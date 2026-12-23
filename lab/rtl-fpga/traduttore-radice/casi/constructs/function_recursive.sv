module function_recursive(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [7:0] f(input [2:0] x); f = x == 0 ? 8'd1 : 8'd2 + f(x - 3'd1); endfunction always @(posedge clk) q <= f(3'd4) + d;
endmodule

