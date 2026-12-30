module n11(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 wire [7:0] w = en ? a : 'z; wire [7:0] v; assign v = en ? a : 8'bz; assign v = !en ? b : 8'bz; assign q = v; assign o = 0;
endmodule
