module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg [1:0] v=0; wire t=v[0]; always @(posedge clk) begin v[0] = 1; v[1] = 0; v[0] = v[1]; end
always @(negedge t) q <= q + b;
endmodule
