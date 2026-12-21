package p;
  logic [3:0] g;
endpackage
module q(input clk, input c, output [3:0] o0, output logic [3:0] o1);
  always @(posedge clk) if (c) p::g <= 4'd4;
  always @(posedge clk) o1 <= o1 + 4'd1;
  assign o0 = p::g;
endmodule
