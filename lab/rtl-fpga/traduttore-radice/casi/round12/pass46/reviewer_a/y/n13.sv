module n13(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 generate if (1) begin : g logic [7:0] z; always_ff @(posedge clk) z <= a; end endgenerate assign q = g.z; assign o = g.z + 1;
endmodule
