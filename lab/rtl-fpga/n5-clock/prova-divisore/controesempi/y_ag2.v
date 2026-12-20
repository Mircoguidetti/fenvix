module sub #(parameter K = 0) (input clk, input e, input [3:0] d, output [3:0] o, output [3:0] p);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) begin m[0] <= K ? d : 4'd5; m[1] <= K ? d : 4'd6; end
  assign o = m[0]; assign p = m[1];
endmodule
module q(input clk, input e, input [3:0] d, output [3:0] o0, output [3:0] o1, output [3:0] p0, output [3:0] p1, output [3:0] o9);
  sub #(1) u1(clk, e, d, o0, p0);
  sub #(0) u2(clk, e, d, o1, p1);
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
