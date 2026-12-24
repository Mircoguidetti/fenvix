//// nb1 
module nb1(input clk, input w, input [7:0] d, output reg [7:0] q); initial begin q = 8'ha5; q[3:0] <= 4'h7; end always @(posedge clk) if (w) q <= d; endmodule
//// nb2 
module nb2(input clk, input w, input [7:0] d, output reg [7:0] q); initial q[3:0] <= 4'h7; always @(posedge clk) if (w) q <= d; endmodule
//// nb3 
module nb3(input clk, input w, input [7:0] d, output reg [7:0] q, output reg [7:0] r); initial begin q <= 8'h11; end initial begin q <= 8'h22; r <= 3; r <= 5; end always @(posedge clk) if (w) begin q <= d; r <= q; end endmodule
//// nb4 
module nb4(input clk, input [1:0] a, input w, input [7:0] d, output [7:0] q); reg [7:0] m [0:3]; integer i; initial begin for (i=0;i<4;i=i+1) m[i] <= i*3+1; m[2] <= 8'hee; end always @(posedge clk) if (w) m[a] <= d; assign q = m[a]; endmodule
//// nb5 
module nb5(input clk, input w, input [7:0] d, output reg [7:0] q, r); initial begin r = 3; q <= r + 1; r = 9; end always @(posedge clk) if (w) begin q <= d; r <= r + q; end endmodule
//// rst0 
module rst0(input clk, input rst, input [7:0] d, output reg [7:0] q, output reg [2:0] c); always @(posedge clk or posedge rst) if (rst) begin q <= 8'h5a; c <= 0; end else begin q <= d; c <= c + 1; end initial c = 6; endmodule
//// rstn0 
module rstn0(input clk, input rst_n, input [7:0] d, output reg [7:0] q, output reg [2:0] c); always @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 8'h5a; c <= 0; end else begin q <= d; c <= c + 1; end initial c = 6; endmodule
//// srl 
module srl(input clk, input ce, input d, input [3:0] a, output q, output reg [3:0] q15); reg [15:0] s = 16'hbeef; always @(posedge clk) if (ce) s <= {s[14:0], d}; assign q = s[a]; always @(posedge clk) q15 <= {q15, s[15]}; endmodule
//// lut6 
module lut6(input [5:0] i, output o); parameter [63:0] INIT = 64'h8000_1234_dead_beef; assign o = INIT[i]; endmodule
//// inibig 
module inibig(input clk, input [9:0] a, output reg [31:0] q); reg [31:0] m [0:1023]; integer i; initial for (i=0;i<1024;i=i+1) m[i] = i * 32'h9e3779b1; always @(posedge clk) q <= m[a]; endmodule
//// lfsri 
module lfsri(input clk, output reg [7:0] q); reg [15:0] l = 16'hace1; always @(posedge clk) begin l <= {l[14:0], l[15]^l[13]^l[12]^l[10]}; q <= l; end endmodule
//// inifn 
module inifn(input clk, input w, output reg [31:0] q, output reg [7:0] r); function automatic [31:0] cr(input [31:0] c); integer k; begin cr = c; for (k=0;k<8;k=k+1) cr = cr[0] ? (cr >> 1) ^ 32'hedb88320 : cr >> 1; end endfunction reg [31:0] t [0:15]; integer i; initial begin for (i=0;i<16;i=i+1) t[i] = cr(i); q = t[3] ^ t[9]; r = 0; while (r < 77) r = r + 5; end always @(posedge clk) begin q <= w ? t[q[3:0]] : q + 1; r <= r + 1; end endmodule
