
module ta3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int K=2; localparam L=(K inside {[-4:4]})?5:6; assign y=L; assign e=5; endmodule 
