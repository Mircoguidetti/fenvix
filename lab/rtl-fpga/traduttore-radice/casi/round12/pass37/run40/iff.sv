module i1(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gx,gy; always @(negedge clk) begin gy <= en; gx <= en ^ d[1]; end always @(posedge gx iff gy) q1 <= d; endmodule
module i2(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gx,gy; always @(negedge clk) gy <= en; always @(negedge clk) gx <= en ^ d[1]; always @(posedge gx iff gy) q1 <= d; endmodule
module i3(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gx,gy; always @(negedge clk) gy = en; always @(negedge clk) gx = en ^ d[1]; always @(posedge gx iff gy) q1 <= d; endmodule
module i4(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gy; always @(posedge clk) gy = en; always @(posedge clk iff gy) q1 <= d; endmodule
module i5(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gy; always @(posedge clk) gy <= en; always @(posedge clk iff gy) q1 <= d; endmodule
module i6(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gy,l; always_latch if(!clk) l=d[0]; wire g=clk&l; always @(posedge clk) gy <= en; always @(posedge g iff gy) q1 <= d; endmodule
module i7(input clk, input en, input [3:0] d, output reg [3:0] q1); logic gy,l; always_latch if(!clk) l=d[0]; wire g=clk&l; always @(posedge clk) gy = en; always @(posedge g iff gy) q1 <= d; endmodule
module i8(input clk, input en, input [3:0] d, output reg [3:0] q1); logic [1:0] c; always @(posedge clk) c <= c+1; always @(posedge c[1] iff c[0]) q1 <= d; endmodule
module i9(input clk, input en, input [3:0] d, output reg [3:0] q1); logic [1:0] c; logic v; always @(posedge clk) begin c <= c+1; v<=en; end always @(posedge c[1] iff v) q1 <= d; endmodule
