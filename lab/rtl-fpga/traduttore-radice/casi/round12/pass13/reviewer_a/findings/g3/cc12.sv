module cc12(input clk, input [7:0] a, output logic [7:0] q);
 logic [7:0] m [0:1]; assign m[0] = 4'd2; assign m[0] = a; assign m[1] = 0; always_ff @(posedge clk) q <= m[a[0]];
endmodule
