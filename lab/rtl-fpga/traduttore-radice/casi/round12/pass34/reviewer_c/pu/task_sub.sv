module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; task st(input v); t = v; endtask always @(posedge clk) begin st(1); st(a[0]); end
wire tt = t & b[0]; always @(posedge tt) q <= q + 1;
endmodule
