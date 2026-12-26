module ge5 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; wire [(P inside {4'd13}) ? 7 : 3 : 0] w = '1; assign e1 = $bits(w) != 8; assign o = $bits(w);
endmodule
