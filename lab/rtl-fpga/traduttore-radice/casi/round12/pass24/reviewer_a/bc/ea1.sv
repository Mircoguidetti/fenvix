module ea1 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [7:0] B = 60; wire [7:0] z; for (genvar i = 0; i < ((B inside {[-3:80]}) ? 4 : 5); i++) assign z[i] = 1; assign z[7:6] = 0; assign o = z; assign e1 = z[4];
endmodule
