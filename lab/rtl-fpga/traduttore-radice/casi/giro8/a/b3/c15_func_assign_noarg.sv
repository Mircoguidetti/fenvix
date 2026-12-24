module c15_func_assign_noarg(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); function automatic logic [3:0] f(); return a ^ b; endfunction
wire [3:0] t = f(); always_ff @(posedge clk) q <= t;
endmodule
