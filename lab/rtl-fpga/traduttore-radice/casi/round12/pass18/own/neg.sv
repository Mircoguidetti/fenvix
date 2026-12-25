module neg(input clk, input [3:0] a, b, input [7:0] d, input [15:0] v, output logic [7:0] o, output r, output logic [15:0] q);
 logic [7:0] m[16]; always_ff @(posedge clk) m[a] <= d; assign o = m[$signed(b)]; assign r = v[$signed(b)];
 always_ff @(posedge clk) q[$signed(a)] <= d[0];
endmodule
