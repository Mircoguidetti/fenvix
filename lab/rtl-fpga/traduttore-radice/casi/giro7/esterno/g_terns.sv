module g_terns(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
reg [7:0] r; assign q = r; always @(posedge clk) r <= (a ? d : d) / d;
endmodule
