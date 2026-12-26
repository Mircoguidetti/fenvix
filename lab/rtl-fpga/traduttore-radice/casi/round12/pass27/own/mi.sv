module mi(input clk, input signed [31:0] s, input signed [7:0] e, input signed [40:0] f, output signed [7:0] o0, output signed [32:0] o1, output logic signed [15:0] o2, output o3);
assign o0 = s ** e; assign o1 = 64'(s ** e); always_ff @(posedge clk) o2 <= s ** f; assign o3 = s ** e; endmodule
