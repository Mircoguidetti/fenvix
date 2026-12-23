// registro che tiene se stesso, con reset asincrono
module t(input clk, input rst, input [3:0] d, output [3:0] y, output [3:0] z); reg [3:0] q, p;
 always @(posedge clk or posedge rst) if (rst) q <= 4'd5; else q <= q;
 always @(posedge clk) if (rst) p <= 4'd6; else p <= p;
 assign y = q, z = p; endmodule
