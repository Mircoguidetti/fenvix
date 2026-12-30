// does the false note bring unknown values into the circuit, and does it excuse a mistake?
module z01 #(parameter int N = 12) (input logic clk, input logic [15:0] m, input logic [N-1:0][7:0] d, output logic [7:0] y);
  always_ff @(posedge clk) y <= d[$countones(m) % N];
endmodule
