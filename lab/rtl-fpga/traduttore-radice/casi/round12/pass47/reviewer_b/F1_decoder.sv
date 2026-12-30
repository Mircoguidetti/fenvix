// a plain address decoder: 100 lanes, an address of 7 bits compared with the number of each lane
module F1_decoder #(parameter int N = 100) (input logic clk, input logic [6:0] a, input logic v, input logic [7:0] d, input logic [6:0] r, output logic [N-1:0] hit, output logic [7:0] q);
  logic [7:0] w [N];
  for (genvar i = 0; i < N; i++) begin : lane
    assign hit[i] = v & (a == 7'(i));
    always_ff @(posedge clk) if (hit[i]) w[i] <= d;
  end
  assign q = r < 7'(N) ? w[r] : '0;
endmodule
