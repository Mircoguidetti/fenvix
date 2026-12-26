module ea4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [7:0] LO = -16; localparam logic [15:0] BASE = 20; typedef enum logic [15:0] {FIRST = BASE + 16'(LO >>> 2), NEXT} e_t; assign o = FIRST; assign e1 = o != 16;
endmodule
