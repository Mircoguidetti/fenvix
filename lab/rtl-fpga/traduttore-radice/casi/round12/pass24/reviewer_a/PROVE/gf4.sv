module gf4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; wire [255:0] x = {4{32'h12345678, 32'h9abcdef0}}; assign o = x[V + P ** 2 -: 8]; assign e1 = o != x[189 -: 8];
endmodule
