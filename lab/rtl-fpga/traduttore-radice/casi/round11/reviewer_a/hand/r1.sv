//// tdp 
module tdp(input clk, input we1, we2, input [1:0] a, b, ra, input [7:0] d1, d2, output [7:0] q); reg [7:0] m [0:3];
always @(posedge clk) if (we1) m[a] <= d1; always @(posedge clk) if (we2) m[b] <= d2; assign q = m[ra]; endmodule
//// tdp5 
module tdp5(input clk, input we1, we2, input [1:0] a, b, ra, input [7:0] d1, d2, output [7:0] q); reg [7:0] m [0:3];
always @(posedge clk) begin if (we1) m[a][7:4] <= d1; if (we1) m[a][3:0] <= d2; end always @(posedge clk) if (we2) m[b] <= d2; assign q = m[ra]; endmodule
//// tdpc 
module tdpc(input clk, input we1, we2, input [1:0] ra, input [7:0] d1, d2, output [7:0] q); reg [7:0] m [0:3];
always @(posedge clk) if (we1) m[1] <= d1; always @(posedge clk) if (we2) m[1] <= d2; assign q = m[ra]; endmodule
//// tdr 
module tdr(input clk, input we1, we2, input [7:0] d1, d2, output [7:0] q); reg [7:0] m;
always @(posedge clk) if (we1) m <= d1; always @(posedge clk) if (we2) m <= d2; assign q = m; endmodule
//// tdr2 
module tdr2(input clk, input we1, we2, input [7:0] d1, d2, output [7:0] q); reg [7:0] m, r;
always @(posedge clk) if (we1) m <= d1; always @(posedge clk) begin r <= d2; if (we2) m <= r; end assign q = m; endmodule
//// tdpbig 
module tdpbig(input clk, input we1, we2, input [9:0] a, b, ra, input [31:0] d1, d2, output reg [31:0] q, q2); reg [31:0] m [0:1023];
always @(posedge clk) begin if (we1) m[a] <= d1; q <= m[a]; end always @(posedge clk) begin if (we2) m[b] <= d2; q2 <= m[b]; end endmodule
