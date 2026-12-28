// j12 byte mask
module t(input clk, input [31:0] a, b, input [3:0] be, output reg hit); wire [31:0] m = {{8{be[3]}}, {8{be[2]}}, {8{be[1]}}, {8{be[0]}}}; always_ff @(posedge clk) hit <= (a & m) == (b & m); endmodule
