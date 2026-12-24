module w_1002(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg [96:0] q1, output reg signed [31:0] q2, output reg [7:0] q3);
  always @(posedge clk) q0 <= (((d >> b) + 8'(7)) ? (32'd5 >>> 40) : ((b - $signed(f)) % (i ? b[2:1] : a)));
  always @(posedge clk) q1 <= (((f - $signed(d)) * (^(1))) < ((f + h) + (40'shc7c3301395 >>> h)));
  always @(posedge clk) q2 <= (((h & a) | (d + 70'h3eebbcff0e40358469)) * ((b >>> a) ? (h | a) : (40'h5900053616 >> h)));
  always @(posedge clk) q3 <= (c ? ((e[61:55] ? i : $signed(e)) >>> a) : ((e + i) - i));
endmodule
