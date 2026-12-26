
module to2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; assign y=b[7:0] inside {s**2}; wire [15:0] q=4'(a[3:0]*a[3:0]); assign e=b[7:0]==q[7:0]; endmodule 
