// register file of N words of 64 bits, each word with its own gated clock (latch), two read ports
module icg (input logic ck, e, output logic g); logic l; always_latch if (!ck) l = e; assign g = ck & l; endmodule
module t42 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, input logic we, input logic [$clog2(N)-1:0] wa, input logic [63:0] d, input logic [1:0][$clog2(N)-1:0] ra, output logic [1:0][63:0] q);
  logic [63:0] m [N]; for (genvar i = 0; i < N; i++) begin : g logic ck; icg u (.ck(clk), .e(we && wa == i), .g(ck)); always_ff @(posedge ck) m[i] <= d; end
  always_comb for (int k = 0; k < 2; k++) q[k] = m[ra[k]];
endmodule
