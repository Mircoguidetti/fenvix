module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb case (1'b1) a[0],a[3]: y=1; a[1]&b[1]: y=2; (a>b): y=3; default: y=4; endcase
always_comb if (a[0]|a[3]) r=1; else if (a[1]&b[1]) r=2; else if (a>b) r=3; else r=4;

endmodule
