module s3(input clk, input [4095:0] d, input [11:0] s, input l, output logic [4095:0] q, output logic [12:0] c);
 always_ff @(posedge clk) begin q <= l ? (d << s) | (d >> (13'd4096 - s)) : {d[2047:0], d[4095:2048]} ^ q; c <= 0; for (int i = 0; i < 4096; i++) if (d[i]) begin c <= 13'(i); end end
endmodule