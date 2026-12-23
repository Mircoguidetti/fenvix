interface bus(input clk); logic [3:0] d; logic v; endinterface
module q(input clk, input we, input [3:0] a, output [3:0] o, output reg [3:0] z);
  bus b(clk);
  always @(posedge clk) begin if (we) b.d <= 4'd6; z <= a; end
  assign o = b.d;
endmodule
