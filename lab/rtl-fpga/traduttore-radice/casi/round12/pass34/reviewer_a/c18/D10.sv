module t(input clk, input [1:0] a, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m [0:3]; reg en; always @(posedge clk) begin m[a] = d; end always @(posedge clk) en <= d[3];
 reg [5:0] l; always_latch if (en) l = m[a]; always_comb q = l; always_comb k = e ? l[0] : m[a][0];
endmodule
