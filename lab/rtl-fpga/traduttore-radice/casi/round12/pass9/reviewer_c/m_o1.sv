module o1(clk, clk2, rst, a, s, y, z, w, p);
 input clk, clk2, rst; input [7:0] a; input [2:0] s; output [7:0] y, z; output [7:0] w; output p; reg [7:0] y, z, w; reg p;
 // CLK: clk=2,clk2=4
 integer i; reg [7:0] m [0:7]; reg [7:0] t; reg q;
 always @(posedge clk or posedge rst) if (rst) for (i=0;i<8;i=i+1) m[i] <= i; else begin for (i=7;i>0;i=i-1) if (a[i]) m[i] <= m[i-1]; m[0] <= a; end
 always @(posedge clk2) begin t = 0; for (i=0;i<8;i=i+1) t = t ^ m[i]; y <= t; end
 always @(*) begin z = 0; for (i=0;i<8;i=i+1) if (s == i) z = m[i]; end
 always @(posedge clk) begin w <= {w[6:0], a[s]}; if (t[0]) w[7] <= 1'b0; end
 always @(m[0] or a) begin p = ^m[0]; for (i=0;i<4;i=i+1) p = p ^ a[i]; end
endmodule
