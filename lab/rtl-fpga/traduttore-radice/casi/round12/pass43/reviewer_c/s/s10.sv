module s10 #(parameter int N=4)(input clk, input [N-1:0] r, input [N-1:0][3:0] pr, output logic [N-1:0] g); // tournament arbiter recursion
 if (N==1) begin assign g = r; end else begin localparam H=N/2; logic [H-1:0] gl, gh; logic [3:0] ml, mh; s10 #(H) l(clk, r[H-1:0], pr[H-1:0], gl); s10 #(H) h(clk, r[N-1:H], pr[N-1:H], gh);
 always_comb begin ml='0; mh='0; for (int i=0;i<H;i++) begin if (gl[i]) ml = pr[i]; if (gh[i]) mh = pr[H+i]; end g = (|gl && (!(|gh) || ml >= mh)) ? N'(gl) : {gh, {H{1'b0}}}; end end endmodule
