module rf_proc_assign(input clk, input [7:0] a, input c, output logic [7:0] q); always @(posedge clk) if (c) assign q = a; else deassign q; endmodule
