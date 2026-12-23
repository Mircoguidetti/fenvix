module real_rtoi_param_fn(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function integer f(input integer x); f = $rtoi(x * 0.7); endfunction localparam N = f(4); always @(posedge clk) q <= N + d;
endmodule

