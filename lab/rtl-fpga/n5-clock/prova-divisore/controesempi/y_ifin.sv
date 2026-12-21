interface bus_if(input clk, input c);
  logic [3:0] r;
  always @(posedge clk) if (c) r <= 4'd4;
endinterface
module q(input clk, input c, output [3:0] o0, output [3:0] o9);
  bus_if b(clk, c);
  assign o0 = b.r;
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
