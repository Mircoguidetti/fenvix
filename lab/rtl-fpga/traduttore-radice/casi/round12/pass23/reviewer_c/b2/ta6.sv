
module ta6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int K=2; logic [(K inside {[-4:4]})?7:3:0] v; assign v=a; assign y=v; assign e=a[7:0]; endmodule 
