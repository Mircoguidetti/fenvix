module r90 #(parameter int N = 4, W = 32) (input logic [N-1:0][W-1:0] d, output logic [W-1:0] q);
  if (N == 1) begin : l assign q = d[0]; end else begin : t localparam int H = N / 2; logic [W-1:0] x, y; r90 #(H, W) u (.d(d[H-1:0]), .q(x)); r90 #(N - H, W) w (.d(d[N-1:H]), .q(y)); assign q = x ^ y; end
endmodule
module n90 #(parameter int N = 1) (input logic clk, input logic [N-1:0][31:0] d, output logic [31:0] q); r90 #(N, 32) a (.d, .q); endmodule
