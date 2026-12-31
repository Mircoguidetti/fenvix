module f1k(input logic clk, input logic we, input logic [7:0] a, input logic [2:0] b, input logic [2:0] d, output logic [4:0][4:0][3:0] x);
  always_ff @(posedge clk) if (we && a < 5) x[a[2:0]][b][3:1] <= d;
endmodule
