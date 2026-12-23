module q(input clk, input en, input [3:0] x, output [3:0] o0, output reg [3:0] o1);
  reg [3:0] l;
  always @* case (x) 4'd1: l = 4'd5; 4'd2: l = 4'd5; default: l = l; endcase
  always @(posedge clk) o1 <= l;
  assign o0 = l;
endmodule
