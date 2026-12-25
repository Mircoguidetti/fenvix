module pv15(input clk, input rst, input [7:0] a, b, input en, input [2:0] sel, output reg [7:0] y, output reg [2:0] first, output reg any, output [7:0] s, output co);
 integer i; reg [7:0] m [0:7];
 adder2 u(m[sel], b, en, s, co);
 always @(posedge clk) if (rst) for (i=0;i<8;i=i+1) m[i] <= 0; else if (en) m[sel] <= a;
 always @* begin first = 0; any = 0; if (en) for (i=7;i>=0;i=i-1) if (a[i]) begin first = i; any = 1; end end
 always @(posedge clk) y <= m[first];
endmodule
module adder2(input [7:0] a, b, input ci, output [7:0] s, output co);
 wire [8:0] c; assign c[0] = ci; assign co = c[8]; assign s = a ^ b ^ c[7:0];
 genvar i; generate for (i=0;i<8;i=i+1) begin : g assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i])); end endgenerate
endmodule
