module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  always @(posedge clk) if (we) o <= 4'b1z00; else o <= a;
endmodule
