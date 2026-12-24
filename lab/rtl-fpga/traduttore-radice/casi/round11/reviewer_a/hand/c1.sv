//// it1
module it1(input clk, sel, input [3:0] e, output reg [3:0] q, output [2:0] o); reg a, b; wire [2:0] k; always @(posedge clk) begin a = ~a; b = e[1]; end assign k[0]=b; assign k[1]=k[0]&~sel; assign k[2]=k[1]^e[0]; always @(posedge a) if (k[2]) q <= e; assign o = k; endmodule
//// it2
module it2(input clk, sel, input [3:0] e, output reg [3:0] q, output [2:0] o); reg a, b; wire [2:0] k; always @(posedge clk) begin a = ~a; b = e[1]; end assign k[0]=b; assign k[1]=k[0]&~sel; assign k[2]=k[1]^e[0]; wire z = |k; always @(posedge a iff z) q <= e; assign o = k; endmodule
//// it3
module it3(input clk, sel, input [3:0] e, output reg [3:0] q, output [2:0] o); reg a, b; wire [2:0] k; always @(posedge clk) begin a <= ~a; b <= e[1]; end assign k[0]=b; assign k[1]=k[0]&~sel; assign k[2]=k[1]^e[0]; always @(posedge a or negedge k[1]) if (!k[1]) q <= 1; else q <= e; assign o = k; endmodule
//// it4
module it4(input clk, sel, input [3:0] e, output reg [3:0] q, output [2:0] o); reg a, b; wire [2:0] k; always @(posedge clk) begin a <= ~a; b <= e[1]; end assign k[0]=b; assign k[1]=k[0]&~sel; assign k[2]=k[1]^e[0]; always_latch if (k[2]) q = e + a; assign o = k; endmodule
//// it5
module it5(input clk, sel, input [3:0] e, output reg [3:0] q, output [2:0] o); reg [2:0] c; wire [2:0] k; always @(posedge clk) c <= c + 1; assign k[0]=c[0]; assign k[1]=k[0]^sel; assign k[2]=k[1]^e[0]; reg m[0:0]; always @(posedge c[1]) if (k[2]) q <= {q[2:0], k[1]}; assign o = k; endmodule
//// it6
module it6(input clk, sel, input [3:0] e, output reg [3:0] q, output [3:0] o); reg [3:0] c; wire [3:0] g; always @(posedge clk) c <= c + 1; assign g[3]=c[3]; assign g[2:0] = g[3:1] ^ c[2:0]; always @(posedge g[2]) q <= q + e; assign o = g; endmodule
//// it7
module it7(input clk, sel, input [3:0] e, output reg [3:0] q, output [3:0] o); reg [3:0] c; reg [3:0] g; always @(posedge clk) c <= c + 1; integer i; always @* begin g[3]=c[3]; for (i=2;i>=0;i=i-1) g[i] = g[i+1]^c[i]; end always @(posedge g[2]) q <= q + e; assign o = g; endmodule
//// it8
module it8(input clk, sel, input [3:0] e, output reg [3:0] q, output [3:0] cy, s); reg [3:0] a; wire [4:0] c; assign c[0]=sel; for (genvar i=0;i<4;i++) begin assign s[i]=a[i]^e[i]^c[i]; assign c[i+1]=(a[i]&e[i])|(c[i]&(a[i]^e[i])); end always @(posedge clk) begin a <= s; if (c[4]) q <= q + 1; end assign cy = c[4:1]; endmodule
//// it9
module it9(input clk, sel, input [3:0] e, output reg [3:0] q, output [3:0] cy, s); reg [3:0] a; wire [4:0] c; assign c[0]=sel; for (genvar i=0;i<4;i++) begin assign s[i]=a[i]^e[i]^c[i]; assign c[i+1]=(a[i]&e[i])|(c[i]&(a[i]^e[i])); end always @(posedge clk) a <= s; always @(posedge clk or posedge c[4]) if (c[4]) q <= 0; else q <= q + 1; assign cy = c[4:1]; endmodule
//// dv1
module dv1(input clk, input [7:0] n, m, output reg [7:0] q, output [3:0] w); reg [7:0] t [0:15]; always @(posedge clk) begin t[n/m] <= n; q <= t[(n/16)%(m/3)]; end wire [15:0] v = {n,m}; assign w = v[(n/m)&7 +: 4]; endmodule
//// dv2
module dv2(input clk, input signed [7:0] n, m, output reg [7:0] q, output [7:0] w); wire [7:0] r [0:7]; for (genvar i=0;i<8;i++) assign r[i] = n / (m + i); always @(posedge clk) q <= r[(n/m)&7] / r[m/n]; assign w = r[r[n/3]/5]; endmodule
//// dv3
module dv3(input clk, input [7:0] n, m, output reg [7:0] q, output [7:0] w); wire [7:0] a = n; wire [7:0] r [0:3]; assign r[0]=n; assign r[1]=m; assign r[2]=n/a; assign r[3]=0/m; always @(posedge clk) q <= r[(m/n)&3] ; assign w = r[(n/a) & 3]; endmodule
//// dv4
module dv4(input clk, input [7:0] x, output reg [3:0] h, t, o, output reg [6:0] sg); function [6:0] s7(input [3:0] v); case (v) 0: s7=7'h3f; 1: s7=6; 2: s7=7'h5b; 3: s7=7'h4f; 4: s7=7'h66; 5: s7=7'h6d; 6: s7=7'h7d; 7: s7=7; 8: s7=7'h7f; 9: s7=7'h6f; default: s7=0; endcase endfunction always @(posedge clk) begin h <= x/100; t <= (x%100)/10; o <= x%10; sg <= s7((x/10)%10) ^ s7(x/100); end endmodule
//// dv5
module dv5(input clk, we, input [9:0] x, y, input [3:0] c, output reg [3:0] q); reg [3:0] vram [0:1199]; wire [10:0] ad = (y/16)*40 + x/16; always @(posedge clk) begin if (we) vram[(y/16)*40 + x/16] <= c; q <= vram[ad]; end endmodule
//// pw1
module pw1(input clk, input [5:0] n, input [2:0] b, output reg [32:0] q, output [39:0] w, output [63:0] z, output [31:0] y, output [7:0] v); always @(posedge clk) q <= 33'd2 ** n; assign w = 40'd1 << n; assign z = 64'd3 ** b; assign y = 2 ** n; assign v = b ** 2; endmodule
//// pc1
module pc1(input clk, a, b, input [3:0] d, output reg [7:0] q); always @(posedge clk iff a) q[3:0] <= d; always @(posedge clk) if (b) q[7:4] <= d; endmodule
//// pc2
module pc2(input clk, clk2, a, b, input [3:0] d, output reg [7:0] q); always @(posedge clk) if (a) q[3:0] <= d; always @(posedge clk2) if (b) q[7:4] <= d; endmodule
//// pc3
module pc3(input clk, rst, a, b, input [3:0] d, output reg [7:0] q); always @(posedge clk or posedge rst) if (rst) q[3:0] <= 0; else q[3:0] <= d; always @(negedge clk) if (b) q[7:4] <= d; endmodule
//// pcl
module pcl(input clk, input [1:0] a, output [3:0] \o[0] , output [3:0] o [0:1], output [3:0] \o[1] ); assign \o[0] = a; assign o[0] = a+1; assign o[1]=a+2; assign \o[1] = a+3; endmodule
