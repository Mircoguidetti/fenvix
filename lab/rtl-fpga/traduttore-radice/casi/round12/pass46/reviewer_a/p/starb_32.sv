module starb_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire [W-1:0] z = a & ~a; logic [W-1:0] y = 9; always @(z or negedge z[0]) y = 7; assign q = y;
endmodule
