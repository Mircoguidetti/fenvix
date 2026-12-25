module bk #(parameter ID=0)(input clk, input [7:0] a, output logic [7:0] q, output logic [3:0] st);
 enum logic [3:0] {S0=1, S1=2, S2=4, S3=8} s, n; initial s = S0; assign st = s;
 always_comb begin n = s; unique case (1'b1) s[0]: if (a[ID]) n = S1; s[1]: n = a[1] ? S2 : S0; s[2]: n = S3; s[3]: n = S0; default: n = S0; endcase end
 always_ff @(posedge clk) begin s <= n; if (s == S2) q <= a ^ q; else if (n == S1) q <= q + 8'(ID); end
endmodule
module v2(input clk, input [7:0] a, output [7:0] q0, q1, output [3:0] s0, s1); bk #(0) b0(clk, a, q0, s0); bk #(2) b1(clk, q0 ^ a, q1, s1); endmodule
