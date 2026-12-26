
module to7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] s; assign s=a; logic [15:0] z; assign z=2**a[3:0]; assign y=z; assign e=16'd1<<a[3:0]; endmodule 
