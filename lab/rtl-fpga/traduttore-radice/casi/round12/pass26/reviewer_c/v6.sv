module v6(input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [7:0] n; always_comb begin n = q; if (a[0]) n[a[3:1]] = a[4]; if (a[5]) n = n + 1; end
always @(posedge clk) q <= n; always_comb case (1'b1) a[0]: r = n; a[1]: r = q; default: r = 0; endcase
endmodule
