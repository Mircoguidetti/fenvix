module q(input clk, input c, output reg [3:0] o, input [$bits(struct packed {logic a; logic b;})-1:0] s);
  always @(posedge clk) if (c) o <= {2'b01, s};
endmodule
