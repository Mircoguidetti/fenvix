module t(input clk, input [6:0] d, output [6:0] q);
real v [0:1];
logic [6:0] r;
always @(posedge clk) r <= d;
assign v[0] = d * 1.5;
assign q = r;
endmodule
