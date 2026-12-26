module c6 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; sub u [V + P ** 2 - 1:180] (.i(1'b1), .o(w)); wire [8:0] w; assign e1 = w != '1; assign o = 0; endmodule module sub(input i, output o); assign o = i;
endmodule
