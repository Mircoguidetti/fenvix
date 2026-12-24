//C clk=2
module t_life(input clk, input ld, input [99:0] d, output reg [99:0] g); integer i; always @(posedge clk) if (ld) g <= d; else for (i = 0; i < 100; i = i + 1) g[i] <= g[(i + 99) % 100] ^ (g[i] | g[(i + 1) % 100]); endmodule
