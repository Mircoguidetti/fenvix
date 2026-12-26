module w10 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [3:0][7:0] V = 32'h12345678; wire [($signed(4'd13) inside {[-4:4]}) ? 5 : 6 : 1] w; assign w = '1; assign o = $bits(w); assign e1 = 0;
endmodule
