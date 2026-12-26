typedef logic signed [7:0] a17; typedef logic [7:0] b17; module p17 #(parameter type T=b17)(input T i,j, output o); assign o=i<j; endmodule
module tt17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire o; p17 #(.T(a17)) u(a[7:0],b[7:0],o); assign y=o; assign e=$signed(a[7:0])<$signed(b[7:0]); endmodule 
