// clock gating with latch, ICG per lane group, scan mux, two clocks async FIFO with gray pointers
module icg (input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module b06 #(parameter int L = 32, W = 16, G = 8) (input logic clk, rst_n, te, se, input logic [L/G-1:0] en, input logic [L-1:0][W-1:0] a, b, input logic clr, output logic [L-1:0][39:0] acc, input logic si, output logic so);
  logic [L/G-1:0] gc; logic [L:0] sc; assign sc[0] = si; assign so = sc[L];
  for (genvar g = 0; g < L/G; g++) begin : gg icg u (.clk, .en(en[g] | clr), .te, .g(gc[g]));
    for (genvar i = 0; i < G; i++) begin : gi localparam int K = g * G + i; logic signed [31:0] p; logic v; 
      always_ff @(posedge gc[g] or negedge rst_n) if (!rst_n) begin p <= 0; acc[K] <= 0; v <= 0; end else if (se) {v, acc[K], p} <= {acc[K], p, sc[K]}; else if (clr) begin acc[K] <= 0; v <= 0; end else begin p <= $signed(a[K]) * $signed(b[K]); v <= 1; if (v) acc[K] <= acc[K] + 40'(p); end
      assign sc[K+1] = v; end end
endmodule
