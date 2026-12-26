module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin case(1'b1) // synopsys parallel_case full_case
 a[0]: y=1; a[1]: y=2; a[2]: y=3; default:y=7; endcase end assign r=a[0]?1:a[1]?2:a[2]?3:7;

endmodule
