module ini26(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  reg [2:0] v0;
  reg [3:0] v1;
  reg [2:0] v2;
  reg [2:0] v3 = 5;
  initial begin v1 = v0; v2 = (v1 == v0); v0 = v2; v1[2:0] = v0; end
  always @(posedge clk) if (a) v0 <= d;
  always @(posedge clk) if (a) v2 <= d;
  always @(posedge clk) begin q0 <= v0; q1 <= v1; q2 <= v2; q3 <= v3; end
endmodule
