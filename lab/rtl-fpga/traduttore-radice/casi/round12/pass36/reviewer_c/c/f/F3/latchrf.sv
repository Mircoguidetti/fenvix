module icg(input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t #(parameter int W=16, D=8)(input logic clk, rst_n, te, we, input logic [2:0] wa, ra, rb, input logic [W-1:0] wd, output logic [W-1:0] qa, qb);
 logic [W-1:0] wq; logic [D-1:0] wc; logic [D-1:0][W-1:0] m; logic gclk; icg g0(.clk, .en(we), .te, .g(gclk)); always_ff @(posedge gclk) wq <= wd;
 for (genvar i=0;i<D;i++) begin : r icg c(.clk, .en(we && wa == i), .te(1'b0), .g(wc[i])); always_latch if (wc[i]) m[i] = wq; end
 assign qa = m[ra]; assign qb = m[rb]; endmodule
