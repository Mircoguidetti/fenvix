module ini21(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg signed [3:0] v0;
  reg [2:0] v1;
  initial begin v1 = ((v0 + v1) < (v0 == v0)); v1[1:0] = v0; if ((v0 == v1)) begin v0[2:0] = v1; end else begin v1 = 8; end v0 = v1; v1[1:0] = v0; v1 = 0; end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
