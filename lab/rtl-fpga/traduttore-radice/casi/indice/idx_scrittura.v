module idx_scrittura(input clk, input [31:0] din, input signed [4:0] n, output reg [31:0] dout, output reg [31:0] r);
  reg [31:0] c;
  always @(*) begin c = 0; c[n+1] = din[n]; end
  always @(posedge clk) begin dout <= c; r[n+1] <= din[0]; end
endmodule
