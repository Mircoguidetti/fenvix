module pc(input c, output reg [7:0] z); initial z = 0; always @(posedge c) z <= z + 1; endmodule
module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; task st(output v); begin v = 1; v = a[0]; end endtask always @(posedge clk) st(t);
pc u(t, z); always @* q = z;
endmodule
