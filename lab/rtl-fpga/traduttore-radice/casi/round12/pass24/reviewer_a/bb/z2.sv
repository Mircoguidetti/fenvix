localparam int W = 5; typedef logic [3:0] t_t;
module z2(input clk, input [7:0] d, output logic [7:0] o, output e1, e2); wire [W-1:0] a = '1; if (1) begin : g wire [W-1:0] b = '1; assign e1 = $bits(b) != 5; localparam int W = 7; wire [W-1:0] c = '1; assign e2 = $bits(c) != 7; end assign o = d; endmodule
