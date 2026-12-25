module c620000088(input clk, rn, e, input [15:0] a, b, output [15:0] oq0, output [15:0] oq1, output [15:0] oq2);
 logic [15:0] q0; initial q0 <= 16'd4029; always_ff @(posedge clk) begin  begin automatic int j; j=0; do begin if (b[j%16]) q0[j%16] <= a[j%16] ^ q0[j%16]; j++; end while (j<100); end end
 typedef struct packed {logic [0:0] h; logic [14:0] l;} Tq1; Tq1 sq1, nq1; always_comb begin nq1 = sq1; if (e) nq1.h = ~a; else nq1.l[5] = a[0]; nq1.l = nq1.l + 1; end always_ff @(posedge clk or negedge rn) if (!rn) sq1 <= '{h:0, default:0}; else sq1 <= nq1; wire [15:0] q1 = sq1;
 logic [3:18] vq2; always_ff @(posedge clk) begin vq2 <= (a^b); vq2[b[1:0]+3] <= e; end wire [15:0] q2 = {vq2[11:18], vq2[3 +: 8]};
 assign oq0 = q0;
 assign oq1 = q1;
 assign oq2 = q2;
endmodule
