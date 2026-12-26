module i5(input clk, c2, rst, input [7:0] d, output logic [7:0] q, r, s); wire rs = rst | (rst & clk); 
always_ff @(posedge clk or posedge rs) if (rs) q <= 0; else q <= d; always_ff @(posedge c2) r <= q; assign s = r; endmodule
