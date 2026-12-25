module ll4(input clk, input [7:0] a, output logic [7:0] y); wire tie1 = 1; wire z0 = 0; wire dbg = z0; logic [7:0] r; logic [7:0] z; string s; real q;
 initial if (dbg) begin q = 1.5; s = "abc"; r = $random; $display("%s %f", s, q); end
 always_ff @(posedge clk or posedge tie1) if (tie1) z <= 3; else z <= a; always_ff @(posedge clk) begin y <= z + r; r <= a; if (dbg) $display("%t", $time); end endmodule
