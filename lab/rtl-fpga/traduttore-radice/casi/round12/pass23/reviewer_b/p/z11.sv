module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb casez(sa) -8'sd1: y=1; 8'b1???????: y=2; default: y=0; endcase assign r=a==a?(sa==-1?1:sa<0?2:0):0;

endmodule
