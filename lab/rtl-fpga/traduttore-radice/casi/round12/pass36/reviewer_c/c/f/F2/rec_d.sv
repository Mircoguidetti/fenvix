module node #(parameter int N = 4)(input logic [N*8-1:0] x, output logic [15:0] y); t #(.N(N)) u(.*); endmodule
module t #(parameter int N = 4)(input logic [N*8-1:0] x, output logic [15:0] y);
  logic [15:0] a, b;
  if (N == 1) begin assign y = x; end else begin
    node #(.N(N/2)) l(.x(x[N/2*8-1:0]), .y(a));
    node #(.N(N/2)) r(.x(x[N*8-1:N/2*8]), .y(b));
    assign y = a + b;
  end
endmodule
