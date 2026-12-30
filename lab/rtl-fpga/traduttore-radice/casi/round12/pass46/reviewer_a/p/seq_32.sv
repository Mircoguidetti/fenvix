module seq_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire [W-1:0] z = r & ~r; logic [W-1:0] y; always @(posedge clk or z) y <= z + 4; assign q = y;
endmodule
