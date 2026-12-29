module ram(input clk, we, input [3:0] a, input [7:0] d, output [7:0] q);
reg [7:0] m [0:15];
always @(posedge clk) if (we) m[a] <= d;
assign q = m[a];
endmodule
module t(input clk, we, input [3:0] a, input [7:0] d, output [7:0] q);
ram u(.clk(!clk), .we(we), .a(a), .d(d), .q(q));
endmodule
