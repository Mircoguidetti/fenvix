module d3 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [7:0] V = 20; logic [7:0] m [256]; always_ff @(posedge clk) begin m[V + P ** 2] <= d; m[189] <= d; end assign o = 0; assign e1 = 0;
endmodule
