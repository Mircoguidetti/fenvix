
module tc7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s,lo,hi; assign s=a; assign lo=-4; assign hi=4; assign y=en&&(s inside {[lo:hi]}); assign e=en&&(a[7:0]<=4||a[7:0]>=8'hfc); endmodule 
