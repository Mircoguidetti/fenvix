module c3 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; function automatic logic [V + P ** 2 - 1:0] f(input x); f = '1; endfunction assign e1 = $countones(f(0)) != 189; assign o = 0;
endmodule
