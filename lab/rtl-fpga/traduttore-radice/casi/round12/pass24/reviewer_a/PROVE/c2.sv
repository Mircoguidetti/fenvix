module c2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; assign o = {(V + P ** 2 - 8'd180){1'b1}}; assign e1 = o != 16'h1ff;
endmodule
