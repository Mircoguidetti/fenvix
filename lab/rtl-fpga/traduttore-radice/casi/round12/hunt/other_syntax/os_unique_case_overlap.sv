module os_unique_case_overlap(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = 0; unique casez (a[3:0]) 4'b???1: y = 1; 4'b??1?: y = 2; 4'b?1??: y = 3; endcase end endmodule
