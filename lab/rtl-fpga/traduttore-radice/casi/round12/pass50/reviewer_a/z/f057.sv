module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] r = 8'h5a; always @(posedge clk) r <= {r[6:0], ^(r & 8'hb8) ^ a[0]}; assign y = r;
endmodule
