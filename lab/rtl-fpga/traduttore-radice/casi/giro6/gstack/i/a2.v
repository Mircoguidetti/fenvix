module a2(input clk, input signed [2:0] n, input d, output reg [31:0] r);
  always @(posedge clk) r[n] <= d;
endmodule
