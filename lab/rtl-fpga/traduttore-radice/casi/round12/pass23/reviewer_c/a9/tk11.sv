
module tk11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=!en inside {1}; assign e=!en; endmodule 
