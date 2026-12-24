//C clk=2
module t_bits(input clk, input ld, input [95:0] d, output reg [95:0] q); integer i; always @(posedge clk) if (ld) q <= d; else begin for (i = 0; i < 32; i = i + 1) begin q[i] <= q[i + 32]; q[i + 32] <= q[i + 64] ^ q[i]; q[i + 64] <= q[i]; end end endmodule
