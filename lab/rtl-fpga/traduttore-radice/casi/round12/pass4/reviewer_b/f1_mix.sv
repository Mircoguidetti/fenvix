module f1_mix(input clk, input [1:0] a, input [2:0] p, input d, input [7:0] y, output [7:0] q);
  logic [7:0] m [4];
  always @(posedge clk) begin
    m[a][p] <= d;     // comes at the end of the tick: one bit
    m[a] = y;         // now: the whole word
  end
  assign q = m[a];
endmodule
