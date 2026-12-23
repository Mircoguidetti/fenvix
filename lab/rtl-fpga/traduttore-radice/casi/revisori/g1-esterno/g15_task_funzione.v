module q(input clk, input we, input [3:0] a, output reg [3:0] o, output [3:0] p);
  reg [3:0] h = 4'd3, k;
  task setv(input [3:0] x); begin h <= x; if (x[0]) k <= 4'd6; end endtask
  always @(posedge clk) begin if (we) setv(a); o <= h; end
  assign p = k;
endmodule
