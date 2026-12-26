module gi9 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
wire [31:0] x = {4{d}} ^ 32'h12345678; assign o = x[U + 16'(S >>> 2) +: 4]; assign e1 = o[3:0] != x[19:16];
endmodule
