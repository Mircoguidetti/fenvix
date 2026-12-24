module c17_task_global_write(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); task g(input [3:0] x); if (x[0]) q <= x + b; else q <= b; endtask always_ff @(posedge clk) g(a);
endmodule
