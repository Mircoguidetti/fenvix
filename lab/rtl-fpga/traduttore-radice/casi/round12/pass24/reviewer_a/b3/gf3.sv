module gf3 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; wire [255:0] x = 256'd1 << 189; assign e1 = !x[V + P ** 2]; assign o = d;
endmodule
