module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb unique case(a) inside 8'b1???_????: y=1; [8'h10:8'h1f],8'h7?: y=2; default: y=0; endcase assign r=a[7]?1:(a[7:4]==1||a[7:4]==7)?2:0;

endmodule
