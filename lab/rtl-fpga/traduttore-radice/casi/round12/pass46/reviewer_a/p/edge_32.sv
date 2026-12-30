module edge_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire [W-1:0] z = ~(a & ~a); wire k = z[0]; logic [W-1:0] y; always_ff @(posedge clk or posedge k) if (k) y <= 3; else y <= b; assign q = y;
endmodule
