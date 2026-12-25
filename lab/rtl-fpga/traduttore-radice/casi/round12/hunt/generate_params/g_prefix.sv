module g_prefix #(parameter N = 7)(input clk, input [N-1:0] a, output [N-1:0] y);
  wire [N-1:0] l [0:$clog2(N)]; assign l[0] = a;
  genvar s, i; generate for (s = 0; s < $clog2(N); s = s + 1) begin : st for (i = 0; i < N; i = i + 1) begin : b if (i >= (1 << s)) assign l[s+1][i] = l[s][i] ^ l[s][i-(1<<s)]; else assign l[s+1][i] = l[s][i]; end end endgenerate
  assign y = l[$clog2(N)];
endmodule
