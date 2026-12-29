module pc(input c, output reg [7:0] z); initial z = 0; always @(posedge c) z <= z + 1; endmodule
module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; always @(posedge clk) begin t = t + 1; t = t + a[0]; end
pc u(t, z); always @* q = z;
endmodule
