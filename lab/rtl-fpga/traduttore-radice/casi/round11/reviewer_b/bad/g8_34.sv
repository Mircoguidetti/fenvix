//C clk=2,clk2=2,clk3=12@1
module g8_34(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [7:0] o);
 reg [2:0] s0 = 7;
 reg s1;
 wire s2;
 reg s3;
 reg [1:0] s4;
 always @(edge s2 or negedge rst_n) if (!rst_n) s3 <= 1; else s3 <= d[2];
 always @* if (a) s1 = b;
 always @(posedge clk2) s0 <= d;
 assign s2 = s0[2];
 always @* if (clk) s4 = d + s1;
 assign o = {s0, s1, s2, s3, s4};
endmodule
