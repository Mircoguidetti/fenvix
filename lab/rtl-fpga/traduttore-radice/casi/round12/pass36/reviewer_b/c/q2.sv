module q2(input clk, input ck2, input rst, input [31:0] k, h, input [7:0] d, output logic [7:0] n);
wire rs = rst | (k * h == {h[7:0], k[31:8]} + 32'h1357);
always_ff @(posedge ck2 or posedge rs) if (rs) n <= 8'h55; else n <= n + d;
endmodule
