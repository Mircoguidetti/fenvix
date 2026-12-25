module t(input clk, input [7:0] a, input [7:0] b, input e, output logic [7:0] q, output logic [3:0] n, output logic [7:0] w);
 // <= in loop on array elements re-read, plus swapped by function; small array with constant places
 logic [7:0] s[4]; always_ff @(posedge clk) begin for (int k=3;k>0;k--) s[k] <= s[k-1] ^ (e ? b : 0); s[0] <= a; if (s[3] == s[1]) n <= n + 1; begin int k; k = 0; while (k < 3 && s[k][0]) begin s[k] <= s[k+1]; k++; end end end assign q = s[3]; assign w = s[b[1:0]]; endmodule
