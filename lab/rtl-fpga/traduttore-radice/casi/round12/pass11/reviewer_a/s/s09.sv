module s09(input clk, input rst, input ld, input [7:0] d, output logic [7:0] q, r, output logic [2:0] rip, output dd, output logic [7:0] gq);
 always_ff @(posedge clk or posedge ld) if (ld) q <= d; else q <= q + 1;
 logic q1, q2; always_ff @(posedge clk) q1 <= d[0]; always_ff @(negedge clk) q2 <= d[1]; assign dd = clk ? q1 : q2;
 always @(negedge clk) rip[0] <= ~rip[0]; always @(negedge rip[0]) rip[1] <= ~rip[1]; always @(negedge rip[1]) rip[2] <= ~rip[2];
 logic en; always_latch if (!clk) en = d[2] | rst; wire gc = clk & en; always_ff @(posedge gc) gq <= gq + d; always_ff @(posedge clk or negedge rst) if (!rst) r <= 8'h11; else if (d[3]) r <= {r[6:0], r[7]};
endmodule
