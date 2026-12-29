module aa1(input logic clk, input logic [7:0] a[4], output logic [7:0] q[4]); always_ff @(posedge clk) q <= '{a[3],a[2],a[1],a[0]}; endmodule
