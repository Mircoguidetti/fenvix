module l10(input clk, we, input [7:0] a, b, output logic [7:0] q, r, s);
logic [2:0] c = 3; always_ff @(posedge clk) c <= c == 4 ? 0 : c + 1; wire t = c == 4; 
always_ff @(posedge t) q <= q + a; always_ff @(negedge c[1]) r <= r + b; always_ff @(posedge c[0] or posedge t) if (t) s <= 1; else s <= s + a;
endmodule
