module t(input clk, input [7:0] a, output logic y, z); localparam logic [7:0] L [3] = '{1,2,255}; localparam int M [3] = '{1,2,-1}; assign y = a inside {L}; assign z = a inside {M}; endmodule
