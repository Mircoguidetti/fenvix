// A type parameter declared in the body of the module; genera.py stops.
module tpb (input logic clk, input logic [7:0] d, output logic [7:0] q);
  parameter type T = logic [3:0];
  initial q = 8'd0;
  always @(posedge clk) q <= d + 8'($bits(T));
endmodule
