module sub(input [3:0] a, output [3:0] y); assign y = a + 4'd1; endmodule
module c4(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] t);
  wire [3:0] y; sub u(t, y);
  task go; t = d; endtask
  always @(posedge clk) begin go(); if (y[0]) o <= y; end
endmodule
