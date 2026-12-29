module t(input clk, input [3:0] s, input [31:0] a, b, c, d, output reg [31:0] y); always @(posedge clk) case (1'b1) // synopsys parallel_case full_case
 s[0]: y <= a; s[1]: y <= b; s[2]: y <= c; s[3]: y <= d; endcase endmodule
