module idx_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire [W-1:0] z = a & ~a; assign q = {b, b} >> 0; assign s = b[(z[1:0] + 3'd7) -: 2]; 
endmodule
