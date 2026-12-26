module sync2 #(parameter W = 1, parameter RV = 1'b0)(input clk, rst_n, input [W-1:0] d, output reg [W-1:0] q); reg [W-1:0] m; always @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= {2*W{RV}}; else {q, m} <= {m, d}; endmodule
module mg1(input clk, rst_n, input [4:0] a, output r, s); sync2 #(.W(1), .RV(1'b1)) u1(clk, rst_n, a[0], r); sync2 #(.W(1), .RV(1)) u2(clk, rst_n, a[1], s); endmodule
