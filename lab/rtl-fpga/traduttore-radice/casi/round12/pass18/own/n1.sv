module n1(input clk, input [3:0] a, b, input [7:0] d, output logic [7:0] o);
 logic [7:0] m[16]; always_ff @(posedge clk) m[$signed(a)] <= d; assign o = m[b];
endmodule
