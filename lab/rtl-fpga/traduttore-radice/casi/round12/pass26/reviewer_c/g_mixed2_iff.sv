module g_mixed2_iff(input clk, input signed [7:0] s, input [7:0] a, output logic [7:0] q, w); localparam W = 1;
always_ff @(posedge clk iff (s inside {200, 16'd65500})) q <= q + 1;
always_ff @(posedge clk iff ((s == 16'sd65500))) w <= w + 1;
endmodule
