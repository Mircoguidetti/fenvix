module n8(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 assign q = {<<{a, b}}; assign o = {<<4{a, b}};
endmodule
