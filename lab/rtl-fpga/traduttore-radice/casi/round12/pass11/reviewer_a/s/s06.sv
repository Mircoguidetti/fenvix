module s06 #(parameter int T [4] = '{3, 1, 4, 1}, parameter P = f(5))(input clk, input [7:0] a, output logic [31:0] o, output logic [7:0] q);
 function automatic int f(int n); f = 1; for (int i = 2; i <= n; i++) f *= i; endfunction
 genvar g; generate for (g = 0; g < 4; g++) begin : l logic [7:0] r; always_ff @(posedge clk) r <= a * 8'(T[g]) + (g > 0 ? l[(g + 3) % 4].r : 8'd1); end endgenerate
 assign o = {l[0].r, l[1].r, l[2].r, l[3].r} ^ P; assign q = l[2].r;
endmodule
