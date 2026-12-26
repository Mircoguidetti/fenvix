module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] T[3]='{9,8,7}; if (T.sum()==24) assign y=1; else assign y=0; assign r=0;

endmodule
