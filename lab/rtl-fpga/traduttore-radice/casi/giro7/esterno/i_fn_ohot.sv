module i_fn_ohot(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
function integer f(input a, input b); f = 9; unique if (a) f = 1; else if (b) f = 2; endfunction localparam N = f(1, 1); always @(posedge clk) q <= d + N;
endmodule
