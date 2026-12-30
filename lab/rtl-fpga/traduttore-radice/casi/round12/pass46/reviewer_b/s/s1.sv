// CDC: pulse synchroniser, handshake bus, gray counter through a function in a package, mux recirculation
package cdc; function automatic logic [4:0] bin2gray(logic [4:0] b); return {b[4], b[4:1] ^ b[3:0]}; endfunction endpackage
module s1 (input ca, cb, rna, rnb, input pa, input [7:0] da, output logic pb, output logic [7:0] db, output logic busy, output logic [4:0] gb);
 logic ta, aa1, aa2; logic [2:0] sb; logic [7:0] ha; (* async_reg = "true" *) logic [4:0] g1, g2; logic [4:0] cnt, gr;
 always_ff @(posedge ca or negedge rna) if (!rna) begin ta <= 0; {aa2, aa1} <= 0; ha <= 0; cnt <= 0; gr <= 0; end else begin {aa2, aa1} <= {aa1, sb[2]}; if (pa && !busy) begin ta <= ~ta; ha <= da; end cnt <= cnt + 1; gr <= cdc::bin2gray(cnt + 5'd1); end
 assign busy = ta ^ aa2;
 always_ff @(posedge cb, negedge rnb) if (!rnb) begin sb <= '0; pb <= 0; db <= '0; {g2, g1} <= '0; end else begin sb <= {sb[1:0], ta}; pb <= sb[2] ^ sb[1]; if (sb[2] ^ sb[1]) db <= ha; {g2, g1} <= {g1, gr}; end
 assign gb = g2;
endmodule
