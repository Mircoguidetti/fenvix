module st_task_reads(input clk, input [7:0] a, b, output logic [7:0] y); task t(input [7:0] x, output [7:0] z); z = x + b; endtask always @* t(a, y); endmodule
