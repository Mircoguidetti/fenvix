module rot3 #(parameter N=SIZE)(input logic clk, input logic [N-1:0][7:0] d, input logic [$clog2(N)-1:0] s, output logic [N-1:0][7:0] a, b);
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin a[i] <= d[(i + s) % N]; b[(i + s) % N] <= d[i]; end
endmodule
