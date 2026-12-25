module os_parallel_case(input clk, input [7:0] a, output reg [7:0] y); always @* case (1'b1) // synopsys parallel_case full_case
 a[0]: y = 1; a[1]: y = 2; a[2]: y = 4; endcase endmodule
