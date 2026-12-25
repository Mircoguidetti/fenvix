module t(input clk, input [7:0] d, input en, output [7:0] o); logic [7:0] q;
always @(posedge clk) q[3:0] <= d[3:0];
always @(posedge clk) if (en) q[7:4] = d[7:4];
assign o = q; endmodule
