module r2(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 int c; logic [7:0] m [16]; always_ff @(posedge clk) if (!rst_n) c <= 0; else begin c <= c + 1; if (c < 16) m[c] <= d; end
 assign o = m[a[3:0]];
endmodule
