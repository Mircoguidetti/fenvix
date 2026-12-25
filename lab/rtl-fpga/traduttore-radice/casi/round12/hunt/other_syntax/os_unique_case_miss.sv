module os_unique_case_miss(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) unique case (a[1:0]) 0: y <= 1; 1: y <= 2; endcase endmodule
