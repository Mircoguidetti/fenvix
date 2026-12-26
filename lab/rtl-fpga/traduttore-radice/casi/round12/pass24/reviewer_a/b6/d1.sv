module d1 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; wire [255:0] x = {8{32'h9abcdef0}}; assign o = x[V + P ** 2 : 180]; assign e1 = o != x[189:180];
endmodule
