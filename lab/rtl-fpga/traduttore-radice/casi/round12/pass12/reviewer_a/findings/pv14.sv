module adder(input [7:0] a, b, input ci, output [7:0] s, output co);
 wire [8:0] c; assign c[0] = ci; assign co = c[8]; assign s = a ^ b ^ c[7:0];
 genvar i; generate for (i=0;i<8;i=i+1) begin : g assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i])); end endgenerate
endmodule
module pv14(input clk, input [7:0] a, b, input en, output reg [7:0] y, output reg [7:0] z, output [7:0] s, output co);
 integer k;
 assign {co,s} = a + b + en;
 always @* begin y = a; if (en) for (k=0;k<8;k=k+1) y[k] = b[7-k]; end
 always @* begin z = 0; for (k=0;k<8;k=k+1) if (a[k]) z[k] = b[7-k]; end
endmodule
