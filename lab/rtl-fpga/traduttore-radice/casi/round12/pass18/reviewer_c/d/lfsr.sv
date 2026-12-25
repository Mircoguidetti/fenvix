module t(input clk, input rst, input [7:0] d, output reg [31:0] crc); function automatic [31:0] nx(input [31:0] c, input [7:0] d); logic fb; nx = c; for (int i = 0; i < 8; i++) begin fb = nx[31] ^ d[7-i]; nx = nx << 1; if (fb) nx ^= 32'h04c11db7; end endfunction
 always_ff @(posedge clk) if (rst) crc <= '1; else crc <= nx(crc, d); endmodule
