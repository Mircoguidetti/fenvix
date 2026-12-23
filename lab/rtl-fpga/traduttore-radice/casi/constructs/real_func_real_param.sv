module real_func_real_param(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function integer f(input real x); f = x * 2; endfunction localparam N = f(2.7); always @(posedge clk) q <= N + d;
endmodule

