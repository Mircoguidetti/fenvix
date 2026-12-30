module b04(input clk, input rstn, input en, input [3:0] i, output reg [3:0] o, output reg [3:0] p); // incomplete sens list & latch
 reg [3:0] t; always @(i) t = en ? i + 1 : i; always @(posedge clk or negedge rstn) if (!rstn) o <= 0; else o <= t; always @(en, t) if (en) p <= t; endmodule
