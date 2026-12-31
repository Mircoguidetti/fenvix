module u05(input logic clk, input logic [8:0] a, output logic [7:0] y);
  logic [7:0] u; int n;
  always_comb begin u = 0; n = 0; while (n < 12) begin u[n] = a[n % 9]; n += 4; end end
  always_ff @(posedge clk) y <= u;
endmodule
