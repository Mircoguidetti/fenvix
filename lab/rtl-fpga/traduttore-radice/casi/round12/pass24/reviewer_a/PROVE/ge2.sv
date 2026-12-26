module ge2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; typedef enum logic [15:0] {A = V + P ** 2, B} e_t; assign e1 = A != 189; assign o = A;
endmodule
