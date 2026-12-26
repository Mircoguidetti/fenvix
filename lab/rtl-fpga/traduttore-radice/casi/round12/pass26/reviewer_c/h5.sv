module h5(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] c; always_ff @(posedge clk) begin c <= c + 1; if (c == 3) c <= 0; case (c) 0, 1: q <= a; 2: begin q <= b; r <= q; end default: ; endcase end
always_ff @(posedge clk) begin s <= 0; s[c[2:0]] <= 1; if (a[0]) s[7:4] <= ~s[7:4]; end
endmodule
