module c16_task_comb(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); reg [3:0] t; task automatic g(input [3:0] x, output [3:0] y); y = x + b; endtask always @* g(a, t); always_ff @(posedge clk) q <= t;
endmodule
