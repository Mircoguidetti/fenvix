module k5(input clk, input arst_n, input [15:0] d, output logic [15:0] q, output logic [3:0] c);
 logic r0, rs; always_ff @(posedge clk or negedge arst_n) if (!arst_n) {rs,r0} <= '0; else {rs,r0} <= {r0,1'b1};
 always_ff @(posedge clk or negedge rs) if (!rs) q <= 16'habcd; else q <= q + d;
 logic div; always_ff @(posedge clk or negedge rs) if (!rs) div <= 0; else div <= ~div;
 always_ff @(posedge div or negedge rs) if (!rs) c <= 0; else c <= c + q[3:0];
endmodule
