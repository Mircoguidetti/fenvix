// o9 the parent resets at time 0 through a task
module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w; task z; w = 4'd5; endtask initial z; s u(clk, w); assign y = w; endmodule
