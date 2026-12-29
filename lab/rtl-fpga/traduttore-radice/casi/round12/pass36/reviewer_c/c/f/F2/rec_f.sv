module inner #(parameter int N = 4)(input logic [N*8-1:0] x, output logic [15:0] y);
  if (N == 1) begin : g_leaf
    assign y = x;
  end else begin : g_split
    logic [15:0] a, b;
    inner #(.N(N/2)) l(.x(x[N/2*8-1:0]), .y(a));
    inner #(.N(N/2)) r(.x(x[N*8-1:N/2*8]), .y(b));
    assign y = a + b;
  end
endmodule
module t(input logic [31:0] x, output logic [15:0] y); inner u(.*); endmodule
