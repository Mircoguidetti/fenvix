module cc1(input clk, input [7:0] a, output [7:0] y, output logic [7:0] q);
 supply0 g; supply1 v; wire [7:0] w; assign w[3:0] = 4'd0; assign w[7:4] = a[3:0]; assign y = w | {8{g}}; always_ff @(posedge clk) q <= w ^ {8{v}};
endmodule
