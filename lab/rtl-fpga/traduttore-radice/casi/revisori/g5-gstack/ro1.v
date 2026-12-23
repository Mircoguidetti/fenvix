module t(input clk, input a, input [3:0] x, output reg [3:0] q);
  task setv(output [3:0] o, input [3:0] i); o = i ^ 4'd3; endtask
  reg [3:0] fv;
  always @(posedge clk) begin q <= fv; if (a) setv(fv, x); end
endmodule
