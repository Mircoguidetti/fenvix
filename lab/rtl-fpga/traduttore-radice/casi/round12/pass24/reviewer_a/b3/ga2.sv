module ga2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
typedef struct packed {logic [15:0] x; logic [7:0] y;} s_t; localparam s_t T = '{x: 3, y: 8'(S / 2)}; assign e1 = T.y != 8'hf8; assign o = T.y;
endmodule
