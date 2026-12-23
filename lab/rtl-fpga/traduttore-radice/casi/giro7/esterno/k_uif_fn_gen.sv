module k_uif_fn_gen(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
function integer f(input integer n); f = 0; unique if (n > 4) f = 1; else if (n > 2) f = 2; else f = 3; endfunction localparam N = f(6); always @(posedge clk) q <= d + N;
endmodule
