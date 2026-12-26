
module tf21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef struct packed {logic [3:-4] x; logic [-1:-2] z;} st; st r; assign r=a; assign y={r.x[-4],r.z[-2],r.x[3:0]}; assign e={a[2],a[0],a[9:6]}; endmodule 
