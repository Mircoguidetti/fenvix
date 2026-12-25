module t(input clk, input [7:0] d, input [2:0] a, output logic [7:0] y, output logic [7:0] z, input go, output logic [3:0] r);
 logic [7:0] m[8]; logic [7:0] last; logic p = 0; always @(posedge clk) begin m[a] = d; p = ~p; end always @(p) y = m[a]; always @(m[2]) last = m[2] ^ m[3]; always @(posedge p) z <= last + m[1];
 logic [4:0] i; always_ff @(posedge clk) if (go) begin i = 0; while (i != {1'b0, r[3:0]}) begin i = i + 5'd1; r[3:0] <= r[3:0] + 4'd1; end end else r <= d[3:0]; endmodule
