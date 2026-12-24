module ord(input clk, input en, input [1:0] i, input [1:0] j, input [3:0] x, input [3:0] y, output reg [3:0] a, output reg [7:0] b, output [3:0] o, output [3:0] o2, output reg [7:0] c, output reg [7:0] f);
 always @(posedge clk) if (en) a <= x;
 always @(posedge clk) if (!en) a <= y;
 always @(posedge clk) b[3:0] <= x;
 always @(posedge clk) if (en) b[7:4] <= y;
 reg [3:0] m [0:3]; assign o = m[j];
 always @(posedge clk) m[i] <= x;
 always @(posedge clk) if (en) m[j] <= y;
 reg [3:0] n [0:3]; assign o2 = n[1] ^ n[2];
 always @(posedge clk) begin n[1] <= x; n[2] <= y; end
 always @(posedge clk) if (en) n[1] <= y;
 always @(posedge clk) begin c = {x, y}; if (en) c[i +: 2] <= y; f = c; end
endmodule
