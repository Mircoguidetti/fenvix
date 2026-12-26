module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb casex(a) 8'b1xxx_0001: y=1; 8'h?3: y=2; default: y=0; endcase assign r=a[7]&&a[3:0]==1?1:a[3:0]==3?2:0;

endmodule
