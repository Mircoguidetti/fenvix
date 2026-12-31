module gate(input logic en = 1'b1, input [3:0] d, output [3:0] y); assign y = d & {4{en}}; endmodule
module t(input a, b, input [3:0] d, output [3:0] y, output logic [3:0] r);
  wire w = a; gate u(.en(w), .d(d), .y(y));

  always_ff @(negedge w) r <= r + 1;
endmodule
