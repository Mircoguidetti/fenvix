module ini20(input clk, input a, input [7:0] d, output reg [7:0] q0, output reg [7:0] q1);
  reg signed [2:0] v0;
  reg [0:0] v1 = 1;
  initial begin if (v1) begin v0[1:0] = (v1 - (v1 - v1)); end if (v0) begin v1 = v0; end else begin v1 = v1; end v0 = v0; end
  initial begin v0 = v0; if (((v0 | v0) ^ (v1 - v0))) begin v1 = ((v1 < v1) ^ 7); end v1 = v1; v0[1:0] = v0; if (((v0 < v1) ^ v0)) begin v1 = ((v1 == v1) < (v1 < v0)); end if (v0) begin v0[1:0] = (v0 & v1); end end
  always @(posedge clk) begin q0 <= v0; q1 <= v1; end
endmodule
