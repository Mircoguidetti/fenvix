module s10(input clk, input [7:0] a, output reg [7:0] q = 8'hA5, output reg [3:0] c, output [15:0] k, output logic [7:0] l);
 localparam real R = 2.5; localparam string S = "ab"; initial begin c = 9; end reg [7:0] rom [0:7]; initial for (int i = 0; i < 8; i++) rom[i] = 8'(i * 3) + (S == "ab" ? 1 : 0);
 always @(posedge clk) begin q <= #1 q ^ a; c <= c + 1'b1; end assign #2 k = {rom[a[2:0]], 8'($bits(rom) + $size(rom) + $left(q) - $high(c))}; wire [3:-4] nn = a; assign l = {nn[-1 -: 3], nn[3], nn[c[1:0] -: 4]};
endmodule
