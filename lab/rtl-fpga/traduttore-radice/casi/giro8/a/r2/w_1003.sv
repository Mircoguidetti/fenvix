module w_1003(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg [64:0] q1, output reg [0:0] q2, output reg [7:0] q3);
  always @(posedge clk) q0 <= ((8'($unsigned(c)) + (b >= a)) << h);
  always @(posedge clk) q1 <= ((h ? ($signed(e) <= i) : (a ^ g[97:92])) ~^ (($unsigned(i) / 32'd5) ^ (f >> a)));
  always @(posedge clk) q2 <= ((~^((f / h[22:21]))) + 40'hf9559fa519);
  always @(posedge clk) q3 <= (((a < e[62:40]) + (d[58:53] * g)) || (($signed(e) >>> h) >>> 6));
endmodule
