module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; reg u=0; always @(posedge clk) begin {t,u} = 3; {u,t} = a[1:0]; end
always @(posedge clk or posedge t) if (t) q <= 0; else q <= q + 1;
endmodule
