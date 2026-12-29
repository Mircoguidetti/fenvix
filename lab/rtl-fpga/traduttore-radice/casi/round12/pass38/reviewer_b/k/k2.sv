module k2(input clk, input rst_n, we, input [2:0] wa, ra, input [7:0] d, output logic [7:0] q, output logic [7:0] r);
logic dv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= ~dv; logic [7:0] m [8]; always_ff @(posedge dv) if (we) m[wa] <= d + q; always_ff @(posedge dv) q <= m[ra]; always_ff @(posedge clk) r <= m[wa] ^ q;
endmodule
