module ra_task_blocking(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire w = x[0]; task t; x = a; endtask always @(posedge clk) begin t; if (w) q <= a; else q <= ~a; end endmodule
