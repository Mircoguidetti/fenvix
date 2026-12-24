//C clk=2
module v_init2(input clk, input [3:0] d, output reg [3:0] y, output reg [3:0] z, output reg [3:0] w); integer i; reg [3:0] m [0:3]; initial begin y = 3; z <= y + 1; for (i = 0; i < 4; i = i + 1) m[i] = i ^ 2; w = m[2]; end always @(posedge clk) begin y <= y + d; z <= z ^ y; w <= m[d[1:0]]; end endmodule
