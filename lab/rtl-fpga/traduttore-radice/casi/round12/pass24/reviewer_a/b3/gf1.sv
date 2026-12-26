module gf1 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; wire [255:0] w; genvar i; for (i = 0; i < V + P ** 2; i = i + 1) assign w[i] = 1; assign w[255:189] = 0; assign e1 = w != {67'd0, {189{1'b1}}}; assign o = 0;
endmodule
