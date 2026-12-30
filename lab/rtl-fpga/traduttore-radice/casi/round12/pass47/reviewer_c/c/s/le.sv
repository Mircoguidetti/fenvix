module le (input logic clk, input logic [3:0] a, output logic [3:0] y, output logic [3:0] z);
  let dbl(x) = 4'(x) * 4'd2;
  logic [3:0] x;
  always_ff @(posedge clk) x <= a;
  assign y = dbl(x); assign z = x;
endmodule
