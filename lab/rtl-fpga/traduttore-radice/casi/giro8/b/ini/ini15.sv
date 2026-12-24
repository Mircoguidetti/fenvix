module ini15(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg [7:0] v0 = 179;
  reg [7:0] v1;
  initial begin v1 = (v0 + v0); if (((v1 | v1) & (v1 + v0))) begin v1 = ((v1 + v0) == (v1 | v0)); end v1 <= v1; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
