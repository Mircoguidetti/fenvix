module t(input clk, te, si, input [3:0] d, input en, output logic so, output logic [3:0] q);
 logic l; always_latch if (~clk) l = en|te; wire g = clk & l; logic lk;
 for (genvar i=0;i<4;i++) begin : s wire x = te ? (i==0 ? si : q[i>0?i-1:0]) : d[i]; always_ff @(posedge g) q[i] <= x; end
 always_latch if (~clk) lk = q[3]; assign so = lk;
endmodule
