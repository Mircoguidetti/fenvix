module d2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; logic [255:0] x; always_comb begin x = 0; x[V + P ** 2 -: 8] = d; end assign o = 0; assign e1 = x[189 -: 8] != d;
endmodule
