module q(input logic clk, input logic we, input logic [1:0] a, input logic [3:0] x, output logic [15:0] o0);
  logic [3:0][3:0] p = 16'h1234;
  always_ff @(posedge clk) if (we) p[a] <= x;
  assign o0 = p;
endmodule
