interface ii; logic [7:0] x; endinterface
module t(input clk, input [1:0] a, input [3:0] d, output [3:0] q, output y);
logic r=0; logic [3:0] k=0; always_ff @(posedge clk) k <= k + d;
logic [3:0] x [2][2];
assign x[0][1][0] = clk & a[0];
assign x[1][0] = x[0][1][0] ? d : x[1][0];
assign q = x[1][0]; assign y = x[0][1][0];
endmodule
