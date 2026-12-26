module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] H=4'b1???; always_comb casez(a) {H,4'h1}: y=1; {4'h2,4'b?}: y=2; default: y=0; endcase assign r=a[7]&&a[3:0]==1?1:a[7:1]==7'h10?2:0;

endmodule
