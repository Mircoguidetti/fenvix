module os_time(input clk, output logic [63:0] q); always @(posedge clk) q <= $time; endmodule
