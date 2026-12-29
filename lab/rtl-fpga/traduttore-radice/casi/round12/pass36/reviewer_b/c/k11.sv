module k11(input clk, input [31:0] k, h, input tm, scan_ck, input [7:0] d, output logic [7:0] s);
 wire ck = tm ? scan_ck : clk;
 always_ff @(posedge ck) if (k * h == {h[7:0], k[31:8]} + 32'h1357) s <= s + d; else s <= s ^ d;
endmodule
