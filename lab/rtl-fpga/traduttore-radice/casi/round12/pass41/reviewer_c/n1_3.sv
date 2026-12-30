module n1 #(parameter N = 3) (input logic clk, en, input logic [N-1:0][7:0] a, output logic [N-1:0][7:0] o);
  for (genvar i = 0; i < N; i++) begin : sk
    logic [7:0] sa [0:i];
    assign sa[0] = a[i];
    for (genvar k = 1; k <= i; k++) begin : d
      always_ff @(posedge clk) if (en) sa[k] <= sa[k-1];
    end
    assign o[i] = sa[i];
  end
endmodule
