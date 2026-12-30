interface vi (input logic clk); logic [3:0] d; endinterface
module le2 (input logic clk, input logic [3:0] a, output logic [3:0] y);
  let dbl(x) = 4'(x) * 4'd2;
  vi x (.clk);
  always_ff @(posedge clk) x.d <= a;
  assign y = dbl(x.d);
endmodule
