module ga3l (input clk, input [7:0] d, output logic [15:0] o, output e1); localparam logic signed [7:0] S = -16; localparam logic [15:0] U = 20;
typedef enum logic [15:0] {X = U + 16'(S >>> 2), Y} e_t; assign e1 = X != 16 || Y != 17; assign o = X;
endmodule
