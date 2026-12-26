module t_fcase(input clk, input [1:0] a, output reg [1:0] o); always @* case (a) // synopsys full_case parallel_case
 0: o = 1; 1: o = 2; 2: o = 3; endcase endmodule
