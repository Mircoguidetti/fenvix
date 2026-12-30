module ini2_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire [W-1:0] z = ~(a & ~a); logic k; initial k = z[0]; always_ff @(posedge clk) if (b[0]) k <= 1; assign q = k;
endmodule
