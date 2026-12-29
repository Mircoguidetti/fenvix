module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) begin q[3:0] <= a; q[7:4] <= q[3:0]; q[a[1:0]] <= en; end assign w=q;
endmodule
