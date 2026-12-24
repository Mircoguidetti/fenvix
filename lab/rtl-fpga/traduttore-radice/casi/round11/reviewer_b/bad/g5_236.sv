//C clk=2
module g5_236(input clk, input rst_n, input a, input b, input [2:0] d, output [8:0] o);
 reg s0;
 reg [2:0] s1 = 5;
 reg [2:0] s2;
 reg s3;
 wire s4;
 always @(posedge clk) begin s1 <= s1 | s0; s1 <= s2; end
 always @(posedge clk) s0 <= s0; always @(posedge clk) if (s1[2]) s0 <= (s2[2] && ~s1[1]);
 assign s4 = s0;
 always @(posedge clk or negedge s3) if (!s3) s3 = 1; else if (s4) s3 = s0;
 always @(b or s0) s2 = d;
 assign o = {s0, s1, s2, s3, s4};
endmodule
