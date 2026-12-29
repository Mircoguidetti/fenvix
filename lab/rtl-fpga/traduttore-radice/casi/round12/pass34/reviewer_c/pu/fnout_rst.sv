module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; task st(output v); begin v = 1; v = a[0]; end endtask always @(posedge clk) st(t);
always @(posedge clk or posedge t) if (t) q <= 0; else q <= q + 1;
endmodule
