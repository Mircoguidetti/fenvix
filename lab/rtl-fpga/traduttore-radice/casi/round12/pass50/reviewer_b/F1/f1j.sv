module f1j(input logic clk, input logic we, input logic [7:0] a, b, input logic [2:0] d, output logic [4:0][4:0][3:0] x);
  always_ff @(posedge clk) if (we && a < 5 && b < 5) x[a][b][3:1] <= d;
endmodule
