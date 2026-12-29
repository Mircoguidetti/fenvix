module pc(input c, output reg [7:0] z); initial z = 0; always @(posedge c) z <= z + 1; endmodule
module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t; reg [3:0] r; always @(posedge clk) r <= a; always @* begin t = 0; case (r[1:0]) 1: t = 1; 2: t = r[2]; endcase end
pc u(t, z); always @* q = z;
endmodule
