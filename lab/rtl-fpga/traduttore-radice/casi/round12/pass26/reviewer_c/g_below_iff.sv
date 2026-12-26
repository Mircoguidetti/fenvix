module g_below_iff(input clk, input signed [7:0] s, input [7:0] a, output logic [7:0] q, w); localparam W = 1;
always_ff @(posedge clk iff (s inside {[-4:4]})) q <= q + 1;
always_ff @(posedge clk iff ((s >= -4 && s <= 4))) w <= w + 1;
endmodule
