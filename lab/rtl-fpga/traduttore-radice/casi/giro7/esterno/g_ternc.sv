module g_ternc(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
localparam P = 1; reg [7:0] r; assign q = r; always @(posedge clk) r <= (P ? d : e) / d;
endmodule
