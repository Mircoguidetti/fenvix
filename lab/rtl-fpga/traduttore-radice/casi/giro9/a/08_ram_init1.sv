// @ ram_init1 - clk=2
module ram_init1(input clk, input we, input [11:0] a, input [31:0] d, output reg [31:0] q); reg [31:0] m [0:4095]; integer i; initial begin for (i = 0; i < 4096; i = i + 1) m[i] = 0; m[0] = 32'h13; end always @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
