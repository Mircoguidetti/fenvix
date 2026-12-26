module ge9 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; if (P inside {[-4:4]}) assign e1 = 0; else assign e1 = 1; assign o = d;
endmodule
