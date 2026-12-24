module c14_func_no_arg_star(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); function automatic logic [3:0] f(); return a ^ b; endfunction
logic [3:0] t; always @* t = f(); always_ff @(posedge clk) q <= t;
endmodule
