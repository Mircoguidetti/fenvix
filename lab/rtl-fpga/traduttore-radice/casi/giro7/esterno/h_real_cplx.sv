module h_real_cplx(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
always @(posedge clk) q <= d + int'((-8.0) ** 0.5);
endmodule
