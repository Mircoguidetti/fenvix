// clock divider, generated clocks, mux of clocks, async reset sync, negedge
module c5(input logic clk, rst_n, input logic en, te, input logic [7:0] d, output logic [7:0] q, qn, qd, output logic [3:0] c);
 logic r1, r2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r2,r1} <= 0; else {r2,r1} <= {r1,1'b1};
 logic dv; always_ff @(posedge clk or negedge r2) if (!r2) dv <= 0; else dv <= ~dv; wire ck2 = te ? clk : dv;
 logic l; always @(clk or en or te) if (!clk) l <= en | te; wire gc = clk & l;
 always_ff @(posedge gc) q <= d; always_ff @(negedge clk) qn <= q ^ d; always_ff @(posedge ck2 or negedge r2) if (!r2) begin qd <= 8'h5a; c<=0; end else begin qd <= q; c <= c+1; end endmodule
