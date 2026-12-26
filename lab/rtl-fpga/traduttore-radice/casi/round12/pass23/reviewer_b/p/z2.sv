module m #(parameter logic [7:0] P=8'h0)(input [7:0] a, output logic [7:0] o); always_comb casez(a) P: o=1; default: o=2; endcase endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
m #(8'b1???_0001) u(a,y[7:0]); assign y[63:8]=0; assign r=a[7]&&a[3:0]==1?1:2;

endmodule
