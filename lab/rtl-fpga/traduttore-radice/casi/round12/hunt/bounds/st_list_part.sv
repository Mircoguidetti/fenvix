module st_list_part(input clk, input [7:0] a, b, output logic [7:0] y); always @(a[3:0] or b[0]) y = a ^ b; endmodule
