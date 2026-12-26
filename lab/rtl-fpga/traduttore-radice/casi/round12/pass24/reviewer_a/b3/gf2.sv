module gf2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; assign o = {{(V + P ** 2 - 180){1'b1}}, d[1:0]}; assign e1 = o[2:0] != {1'b1, d[1:0]} || o[11] || !o[10];
endmodule
