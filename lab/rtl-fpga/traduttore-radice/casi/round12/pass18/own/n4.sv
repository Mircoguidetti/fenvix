module n4(input clk, input signed [3:0] a, input [3:0] b, input [7:0] d, output logic [7:0] o);
 logic [7:0] m[-8:7]; always_ff @(posedge clk) m[a] <= d; assign o = m[$signed(b)];
endmodule
