module q(input clk, input we, input [3:0] a, input [3:0] b, output [3:0] o0, output [3:0] o1, output [7:0] o2);
  reg [3:0] sm [0:1];
  always @(posedge clk) if (we) begin sm[0] <= a; sm[1] <= 4'd5; end
  if (1) begin : g
    reg [7:0] sm = 8'd0;
    always @(posedge clk) sm[7:4] <= b;
    always @(posedge clk) if (we) sm[3:0] <= 4'd0;
  end
  assign o0 = sm[0];
  assign o1 = sm[1];
  assign o2 = g.sm;
endmodule
