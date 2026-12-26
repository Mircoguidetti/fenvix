module b1(input clk, input rst_n, input we, input [1:0] wa, ra, input [7:0] d, output reg [7:0] q);
 reg [7:0] m [0:3]; integer i; always @(posedge clk or negedge rst_n) if (!rst_n) begin for (i=0;i<4;i=i+1) m[i] <= 8'h00; q <= 0; end else begin if (we) m[wa] <= d; q <= m[ra]; end
endmodule
module b2(input clk, input rst_n, input we, input [9:0] wa, ra, input [7:0] d, output reg [7:0] q);
 reg [7:0] m [0:1023]; integer i; always @(posedge clk or negedge rst_n) if (!rst_n) begin for (i=0;i<1024;i=i+1) m[i] <= 8'h00; q <= 0; end else begin if (we) m[wa] <= d; q <= m[ra]; end
endmodule
module b3(input clk, input rst_n, input we, input [1:0] wa, ra, input [7:0] d, output [7:0] q);
 reg [7:0] m [0:3]; always @(posedge clk or negedge rst_n) if (!rst_n) begin m[0] <= 5; m[2] <= 9; end else if (we) m[wa] <= d; assign q = m[ra];
endmodule
module b4(input [7:0] a, b, c, input signed [3:0] s, output [7:0] y, z, w); assign y = a == b ? a : c; assign z = a == b ? b : c; assign w = a == 8'd7 ? a : a != c ? c : b; endmodule
module b5(input clk, input arst, input [2:0] wa, input [7:0] d, input [2:0] ra, output [7:0] q);
 typedef struct packed {logic [3:0] h, l;} s_t; s_t m [8]; always_ff @(posedge clk, posedge arst) if (arst) m <= '{default:8'hA5}; else m[wa].l <= d[3:0]; assign q = m[ra]; endmodule
