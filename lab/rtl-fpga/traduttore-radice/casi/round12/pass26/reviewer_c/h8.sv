module h8(input clk, arst_n, input [7:0] a, b, output logic [7:0] q, r, s);
wire rr = !arst_n; always_ff @(posedge clk, posedge rr) if (rr) q <= 0; else q <= q + 1; logic s1; always_ff @(posedge clk or negedge arst_n) if (!arst_n) s1 <= 0; else s1 <= 1;
always_ff @(posedge clk or negedge s1) if (~s1) r <= '1; else r <= r - a; always_ff @(posedge clk or negedge arst_n) if (!arst_n) s <= a; else if (b[0]) s <= b;
endmodule
