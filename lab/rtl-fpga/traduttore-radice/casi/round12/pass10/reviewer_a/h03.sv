module h03(input clk, input [2:0] a, input [31:0] x, output reg signed [31:0] t, output reg [31:0] q);
  reg signed [31:0] d;
  always_comb begin d = -1; case (a) 0: d = 32'sh80000000 / 2; 1: d = 32'sh80000000 / $signed({32{a[0]}}); 2: d = 5; 5: d = 9; default: d = -7; endcase end
  always @(posedge clk) begin t <= d; q <= x + d; end
endmodule
