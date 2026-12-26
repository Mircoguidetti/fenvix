module c4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; typedef struct packed {logic [V + P ** 2 - 1:0] a; logic b;} s_t; s_t q; assign q = '1; assign e1 = $bits(s_t) != 190; assign o = $bits(q);
endmodule
