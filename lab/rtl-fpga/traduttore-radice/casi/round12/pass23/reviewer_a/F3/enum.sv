//# enum
module t(input clk, input [7:0] d, output [31:0] o); localparam signed [7:0] S = -9; localparam [31:0] B = 7; typedef enum logic [31:0] {A = B + 32'(S / 3), C} e; assign o = d == A ? 1 : d == C ? 2 : 0; endmodule
