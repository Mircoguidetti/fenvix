module n4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [3:0][7:0] V = 32'h12345678; typedef enum int {A = (P inside {[4'd12:4'd14]}) ? 5 : 6, B} e_t; assign o = A; assign e1 = 0;
endmodule
