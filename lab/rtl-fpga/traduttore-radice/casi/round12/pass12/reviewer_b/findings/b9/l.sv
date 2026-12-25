//T l1
//T l2
//T l3
//T l4
//T l5
//T l6
//T l7
//T l8
//T l9
module rip(input [7:0] a, b, output [7:0] sum, output co); wire [8:0] c; genvar g; assign c[0] = 1'b0; assign co = c[8]; generate for (g = 0; g < 8; g = g + 1) begin : add assign sum[g] = a[g] ^ b[g] ^ c[g]; assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g])); end endgenerate endmodule
module l1(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); reg [7:0] tmp; rip r(a, b, q, ); always @* begin y = a; if (s) begin tmp = q ^ b; y = tmp + 1; end end endmodule
module l2(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); reg l; wire co; rip r(a, b, q, co); always @* if (!clk) l = co; wire g = clk & l; always @(posedge g) y <= a; endmodule
module l3(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); integer i; rip r(a, b, q, ); always @* begin y = a; if (s) for (i = 0; i < 8; i = i + 1) if (q[i]) y = y ^ i; end endmodule
module l4(input clk, input [7:0] a, b, input s, output reg [7:0] y, output reg [7:0] z, output [7:0] q); integer i; rip r(a, b, q, ); always @* begin y = a; if (s) for (i = 0; i < 8; i = i + 1) if (q[i]) y = y ^ i; end always @(posedge clk) if (s) for (i = 0; i < 8; i = i + 1) z[i] <= q[7-i]; endmodule
module l5(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); reg [7:0] tmp; rip r(a, b, q, ); always @* begin case ({s, a[0]}) 0: y = a; 1: begin tmp = q + 3; y = tmp ^ tmp[7:4]; end 2: begin tmp = b; y = ~tmp; end default: y = 0; endcase end endmodule
module l6(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); rip r(a, b, q, ); always_comb begin y = a; if (s) begin automatic logic [7:0] tmp; tmp = q ^ b; y = tmp + 1; end end endmodule
module l7(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); reg [7:0] tmp; rip r(a, b, q, ); always @(posedge clk) begin if (s) begin tmp = q ^ b; y <= tmp + 1; end end endmodule
module l8(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); reg co2; wire co; rip r(a, b, q, co); always_latch if (s) y = q; endmodule
module l9(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] q); rip r(a, b, q, ); always @* begin : blk reg [7:0] tmp; y = a; if (s) begin tmp = q ^ b; y = tmp + 1; end end endmodule
