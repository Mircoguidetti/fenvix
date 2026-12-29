module t #(parameter int N = 4)(input logic [N*8-1:0] x, output logic [15:0] y);
  if (N == 1) begin : g_leaf
    assign y = x;
  end else begin : g_split
    logic [15:0] a [2];
    for (genvar i = 0; i < 2; i++) begin : g_half
      t #(.N(N/2)) u(.x(x[i*(N/2)*8 +: N/2*8]), .y(a[i]));
    end
    assign y = a[0] + a[1];
  end
endmodule
