module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb casez({w,a}) {32'h?0??_1234,8'h??}: y=1; {32'b?,8'h0?}: y=2; default: y=0; endcase assign r=(w[27:24]==0&&w[15:0]==16'h1234)?1:a[7:4]==0&&w[31:0]==w?2:0;

endmodule
