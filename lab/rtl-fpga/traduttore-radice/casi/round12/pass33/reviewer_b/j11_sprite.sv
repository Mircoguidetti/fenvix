// a 16 x 16 sprite: colour c inside of the window, the background outside
module t(input clk, input [10:0] x, y, sx, sy, input [23:0] c, bg, output reg [23:0] rgb); wire on = x >= sx && x < sx + 16 && y >= sy && y < sy + 16; always @(posedge clk) rgb <= on ? c ^ {x[3:0], 16'd0, y[3:0]} : bg; endmodule
