// two processes with a variable of their own with the same name; and two tasks/functions
module t_fpast(input clk, input [3:0] a, b, output logic y, z, output bad); wire ra = a[0]; 
 if (1) begin : tx wire busy = a[0]; always_ff @(posedge clk) y <= $fell(busy); end if (1) begin : rx wire busy = b[0]; always_ff @(posedge clk) z <= $fell(busy); end
 logic pa, pb, g, h; always_ff @(posedge clk) begin pa <= a[0]; pb <= b[0]; g <= pa & !a[0]; h <= pb & !b[0]; end assign bad = y != g || z != h; endmodule
module t_smpl(input clk, input [3:0] a, b, output logic [3:0] y, z, output bad);
 if (1) begin : tx wire [3:0] v = a; always_ff @(posedge clk) y <= $sampled(v); end if (1) begin : rx wire [3:0] v = b; always_ff @(posedge clk) z <= $sampled(v); end
 logic [3:0] g, h; always_ff @(posedge clk) begin g <= a; h <= b; end assign bad = y != g || z != h; endmodule
module t_stab(input clk, input [3:0] a, b, output logic y, z, output bad);
 for (genvar i = 0; i < 2; i++) begin : p wire [3:0] v = i ? b : a; logic hit; always_ff @(posedge clk) hit <= $stable(v); end assign y = p[0].hit, z = p[1].hit;
 logic [3:0] pa, pb; logic g, h; always_ff @(posedge clk) begin pa <= a; pb <= b; g <= pa == a; h <= pb == b; end assign bad = y != g || z != h; endmodule
module t_past2(input clk, input [3:0] a, b, output logic [3:0] y, z, output bad);
 for (genvar i = 0; i < 2; i++) begin : p wire [3:0] v = i ? b : a; logic [3:0] h; always_ff @(posedge clk) h <= $past(v, 2); end assign y = p[0].h, z = p[1].h;
 logic [3:0] a1, a2, b1, b2, g, h; always_ff @(posedge clk) begin a1 <= a; a2 <= a1; g <= a2; b1 <= b; b2 <= b1; h <= b2; end assign bad = y != g || z != h; endmodule
module t_asr(input clk, input [1:0] rq, gn, output logic [1:0] err, output bad); logic [1:0] e, p; logic f;
 for (genvar i = 0; i < 2; i++) begin : ln wire q = rq[i]; assert property (@(posedge clk) $rose(q) |-> gn[i]) else err[i] <= 1; end always_ff @(posedge clk) begin f <= 1; p <= rq; e <= e | (rq & ~p & ~gn); end assign bad = err != e; endmodule
module t_scl(input clk, input [1:0] a, output logic [1:0] y, output bad); logic [2:0] c; always_ff @(posedge clk) c <= c + 1; // same-named clocks
 logic [7:0] d; always_ff @(negedge clk) d <= {d[6:0], a[0]}; for (genvar i = 0; i < 2; i++) begin : g wire ck = c[i]; always_ff @(posedge ck) y[i] <= $past(d[0]); end
 logic [1:0] p, h; always_ff @(posedge c[0]) begin p[0] <= d[0]; h[0] <= p[0]; end always_ff @(posedge c[1]) begin p[1] <= d[0]; h[1] <= p[1]; end assign bad = y != h; endmodule
