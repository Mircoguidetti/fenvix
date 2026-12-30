module t(input clk, input [2:0] a, output logic [7:0] q, r, output logic [3:0] s);
logic [7:0] m [8]; logic [7:0] n [0:7]; initial $readmemh("/tmp/rev_g47_a/findings/i/b.hex", m); initial $readmemh("/tmp/rev_g47_a/findings/i/b.hex", n, 2, 5);
always_ff @(posedge clk) begin q <= m[a]; r <= n[a]; if (a == 7) n[0] <= q; end assign s = m[a][3:0];
endmodule
