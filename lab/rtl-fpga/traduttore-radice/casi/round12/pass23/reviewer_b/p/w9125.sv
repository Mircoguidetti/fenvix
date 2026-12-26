module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic l; always_latch if(!clk) l=^{a[0],24'd0,b[6:0]}; assign y=l; logic l2; always_latch if (!clk) l2=a[0]^b[0]^b[1]^b[2]^b[3]^b[4]^b[5]^b[6]; assign r=l2;

endmodule
