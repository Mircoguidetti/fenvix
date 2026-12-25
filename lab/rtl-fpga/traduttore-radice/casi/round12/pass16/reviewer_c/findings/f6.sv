module f6(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q, n; always_comb begin n = q; if (en) n[a[2:0]] = d[0]; end
 always_ff @(posedge clk) q <= n; assign o = q;
endmodule
