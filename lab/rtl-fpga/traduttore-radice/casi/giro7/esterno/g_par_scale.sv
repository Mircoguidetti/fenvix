module cc #(parameter [7:0] K = 1)(input [7:0] x, output [7:0] z); assign z = (x * K) / x; endmodule 
module g_par_scale(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 wire [7:0] z; cc u(d, z); reg [7:0] r; assign q = r; always @(posedge clk) r <= z;
endmodule
