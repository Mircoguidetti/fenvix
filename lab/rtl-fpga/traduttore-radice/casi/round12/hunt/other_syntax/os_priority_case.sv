module os_priority_case(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = 9; priority case (1'b1) a[0]: y = 1; a[1]: y = 2; endcase end endmodule
