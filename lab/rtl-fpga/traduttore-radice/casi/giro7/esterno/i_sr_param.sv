module i_sr_param(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
localparam shortreal K = 0.7; always @(posedge clk) q <= d + int'(K * 5);
endmodule
