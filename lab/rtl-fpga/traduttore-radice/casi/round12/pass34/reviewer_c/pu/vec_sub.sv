module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg [1:0] v=0; wire t = v[1]; always @(posedge clk) begin v = 2; v = a; end
wire tt = t & b[0]; always @(posedge tt) q <= q + 1;
endmodule
