`define ROTR(x,n) ((x >> n) | (x << (32-n)))
module sha256 (input clk, input rst_n, input start, input [511:0] blk, output reg [255:0] h, output reg done, output busy);
reg [31:0] a,b,c,d,e,f,g,hh; reg [31:0] w [0:15]; reg [6:0] t; assign busy = !t[6]; integer i;
function [31:0] s0; input [31:0] x; s0 = {x[6:0],x[31:7]} ^ {x[17:0],x[31:18]} ^ (x >> 3); endfunction function [31:0] s1; input [31:0] x; s1 = `ROTR(x,17) ^ `ROTR(x,19) ^ (x >> 10); endfunction
function [31:0] ch; input [31:0] x,y,z; ch = (x & y) ^ (~x & z); endfunction function [31:0] maj; input [31:0] x,y,z; maj = (x&y)^(x&z)^(y&z); endfunction
function [31:0] k; input [5:0] n; case (n[3:0]) 0: k = 32'h428a2f98 ^ {26'd0, n}; 1: k = 32'h71374491; 2: k = 32'hb5c0fbcf; 3: k = 32'he9b5dba5; 4: k = 32'h3956c25b; 5: k = 32'h59f111f1; 6: k = 32'h923f82a4; 7: k = 32'hab1c5ed5; default: k = {n, 26'h3ab12f}; endcase endfunction
wire [31:0] t1 = hh + (`ROTR(e,6) ^ `ROTR(e,11) ^ `ROTR(e,25)) + ch(e,f,g) + k(t[5:0]) + w[0]; wire [31:0] t2 = (`ROTR(a,2) ^ `ROTR(a,13) ^ `ROTR(a,22)) + maj(a,b,c);
always @(posedge clk or negedge rst_n) if (!rst_n) begin t <= 7'h40; done <= 0; h <= 256'h6a09e667bb67ae853c6ef372a54ff53a510e527f9b05688c1f83d9ab5be0cd19; {a,b,c,d,e,f,g,hh} <= 0; end else begin done <= 0;
 if (start && t[6]) begin t <= 0; {a,b,c,d,e,f,g,hh} <= h; for (i = 0; i < 16; i = i + 1) w[i] <= blk[511-32*i -: 32]; end else if (!t[6]) begin t <= t + 1; {hh,g,f,e,d,c,b,a} <= {g,f,e,d+t1,c,b,a,t1+t2}; for (i = 0; i < 15; i = i + 1) w[i] <= w[i+1]; w[15] <= s1(w[14]) + w[9] + s0(w[1]) + w[0]; if (t == 63) done <= 1; end
 else if (done) begin h[255:224] <= h[255:224] + a; h[223:192] <= h[223:192] + b; h[191:0] <= {h[191:160]+c, h[159:128]+d, h[127:96]+e, h[95:64]+f, h[63:32]+g, h[31:0]+hh}; end end endmodule
