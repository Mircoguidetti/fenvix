module t(input clk, input [31:0] d, output logic y); localparam logic [7:0] L [2] = '{8'd3, 8'd200}; assign y = d[7:0] inside {L}; endmodule
