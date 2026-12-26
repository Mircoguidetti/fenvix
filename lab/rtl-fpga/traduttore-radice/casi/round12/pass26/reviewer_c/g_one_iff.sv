module g_one_iff(input clk, input signed [7:0] s, input [7:0] a, output logic [7:0] q, w); localparam W = 1;
always_ff @(posedge clk iff ((a ^ {8{W'('1)}}) == 0)) q <= q + 1;
always_ff @(posedge clk iff (a == 8'hff)) w <= w + 1;
endmodule
