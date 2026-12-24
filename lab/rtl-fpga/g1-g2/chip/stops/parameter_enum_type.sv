// A parameter of an enum type declared in the module: the wrapper cannot write its type; genera.py stops.
module pet (input logic clk, input logic [7:0] d, output logic [7:0] q);
  typedef enum logic [1:0] {PA, PB} pet_t;
  parameter pet_t P = PB;
  initial q = 8'd0;
  always @(posedge clk) q <= d + {6'd0, P};
endmodule
