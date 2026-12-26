`define OPC 8'b1???_0001
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb casez(a) `OPC: y=1; 8'bzz1z_zzz0: y=2; default: y=0; endcase assign r=a[7]&&a[3:0]==1?1:a[5]&&!a[0]?2:0;

endmodule
