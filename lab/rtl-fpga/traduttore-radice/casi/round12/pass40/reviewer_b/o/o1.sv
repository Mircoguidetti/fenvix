// wide signed: 128-bit accumulators, shifts, multiply, compare, rounding to even
module o1(input clk, input signed [127:0] a, input signed [95:0] b, input [6:0] s, input signed [8:0] sh, output logic signed [127:0] r, m, output logic signed [63:0] t, output logic [3:0] c, output logic [127:0] e);
 always_ff @(posedge clk) begin r <= sh>=0 ? a<<<sh : a>>>(-sh); m <= 128'(b)*$signed(a[31:0]); t <= 64'((a + (128'sd1<<<s))>>>s); e <= (a>>s)+((a>>(s-7'd1)) & 128'd1 & {127'd0,(|(a & ((128'd1<<(s-7'd1))-128'd1)))|a[s]}); end
 assign c={a<b, a[s], $signed(a[127:64])<$signed(b[95:32]), &b[95-:40]};
endmodule
