module gi5 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic [31:0] T = {U + 16'(S >>> 2), 16'd1}; assign e1 = T[31:16] != 16; assign o = T[31:16];
endmodule
