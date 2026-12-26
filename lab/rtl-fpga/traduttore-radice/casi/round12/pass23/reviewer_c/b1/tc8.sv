
module tc8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; localparam signed [7:0] LO=-4,HI=4; assign s=a; assign y=en&&(s inside {[LO:HI]}); assign e=en&&(a[7:0]<=4||a[7:0]>=8'hfc); endmodule 
