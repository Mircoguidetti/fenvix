module le4 (input logic clk, input logic [3:0] a, b, output logic [3:0] y, output logic z);
  typedef enum logic [1:0] {A, B} s_e; s_e s; let dbl(x) = 4'(x) * 4'd2;
  logic [3:0] x;
  always_ff @(posedge clk) begin x <= a; s <= s == A ? B : A; end
  always_comb begin y = dbl(b); z = s == A; end
endmodule
