module t(input clk, input [6:0] d, output [6:0] q);
string s [0:1];
logic [6:0] r = 1;
always @(posedge clk) r <= d;
assign s[0] = "abc";
assign q = r;
endmodule
