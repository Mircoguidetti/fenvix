module g_four(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
reg [3:0] s; always @(posedge clk) s <= (b & 4'hf) / b; assign q = s;
endmodule
