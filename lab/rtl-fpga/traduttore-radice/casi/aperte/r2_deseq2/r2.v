module q(input clk, input rst_n, input [3:0] x, output o0);
  reg r1 = 0; reg [1:0] l;
  always @(posedge clk or negedge rst_n) if (!rst_n) r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end
  assign o0 = r1;
endmodule
