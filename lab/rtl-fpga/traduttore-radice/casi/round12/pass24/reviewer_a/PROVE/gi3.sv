module gi3 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
typedef struct packed {logic [15:0] x; logic [7:0] y;} s_t; localparam s_t T = '{x: U + 16'(S >>> 2), y: 8'd1}; assign e1 = T.x != 16; assign o = T.x;
endmodule
