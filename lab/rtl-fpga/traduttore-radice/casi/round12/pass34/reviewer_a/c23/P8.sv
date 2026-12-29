module t(input clk, input e, input [7:0] d, output [7:0] o);
 reg [6:0] m; always @(posedge clk) if (e) m[6 -: 3] <= d[2:0]; else m[6 +: 3] <= d[5:3]; assign o = m + 1;
endmodule
