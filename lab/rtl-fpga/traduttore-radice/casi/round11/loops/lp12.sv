module lp12(input clk, input en, input [5:0] d, output reg a, output reg [1:0] c, output reg [5:0] q2);
 reg open2=0, half=0; always @(negedge clk) open2 <= en; always @(negedge clk) half <= ~half; wire g = ~clk & open2;
 always @(negedge clk) q2 <= d ^ q2;
 wire [3:1] k; assign k[3] = k[2] ^ d[3]; assign k[2] = k[1] | d[2]; assign k[1] = q2[1]^d[1];
 initial begin a=0; c=0; end always @(posedge g) a = k[3];
 always @(posedge a) c <= c + 1;
endmodule
