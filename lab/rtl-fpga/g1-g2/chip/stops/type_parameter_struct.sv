// A type parameter whose default is a struct written there: the wrapper's copy of it would be another type, so it would
// never build; genera.py stops.
module tps #(parameter type T = struct packed {logic [3:0] a; logic [3:0] b;}) (input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 8'd0;
  always @(posedge clk) q <= d + 8'($bits(T));
endmodule
