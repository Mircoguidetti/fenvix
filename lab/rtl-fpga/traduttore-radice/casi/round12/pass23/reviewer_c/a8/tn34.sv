
module tn34(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y[15:0]=$signed(a[7:0])%8'sd7; assign y[63:16]=0; int q; assign q=$signed(a[7:0]); wire [15:0] qq=q-(q/7)*7; assign e=qq; endmodule 
