module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb case (a) inside [8'd3:8'd9],8'd20: y=1; 8'b1???0001: y=2; default: y=3; endcase
always_comb if ((a>=3&&a<=9)||a==20) r=1; else if (a[7]&&a[3:0]==1) r=2; else r=3;

endmodule
