module k_both_edges(input clk, input [7:0] d, output logic [7:0] p, n, output [7:0] o); always_ff @(posedge clk) p <= d ^ n; always_ff @(negedge clk) n <= p + d; assign o = clk ? p : n; endmodule
