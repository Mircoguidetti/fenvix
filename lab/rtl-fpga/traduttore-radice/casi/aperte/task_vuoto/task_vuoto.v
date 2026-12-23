module q(input clk, input [3:0] a, output [3:0] o);
  reg [3:0] r = 4'd9; task niente; begin end endtask
  always @(posedge clk) begin niente; r <= a; end
  assign o = r;
endmodule
