//C clk=2,clk2=2
module g4_167(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [12:0] o);
 reg s0 = 0;
 reg s1;
 wire s2;
 reg [2:0] s3;
 reg [2:0] s4 = 3;
 wire [1:0] s5;
 wire [1:0] s6;
 always @(posedge clk2 or negedge rst_n) if (!rst_n) s3 <= 2; else s3 <= s5;
 always @* if (clk) s1 = b;
 always @(posedge s2) if (!s2) s4 <= 0; else if (a) s4 <= s4 + 1; else s4 <= s2 | b;
 always @(negedge clk2 or negedge rst_n) if (!rst_n) s0 <= 1; else s0 <= s0;
 assign s2 = ~a;
 assign s6 = {a, d[2]};
 assign s5 = d;
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
