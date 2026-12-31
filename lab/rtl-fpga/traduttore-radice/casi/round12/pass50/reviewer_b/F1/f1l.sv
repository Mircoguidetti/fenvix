module f1l(input logic clk, input logic we, input logic [5:0] a, input logic [2:0] d, output logic [4:0][4:0][3:0] x);
  always_ff @(posedge clk) if (we && a < 25) x[a / 5][a % 5][3:1] <= d;
endmodule
