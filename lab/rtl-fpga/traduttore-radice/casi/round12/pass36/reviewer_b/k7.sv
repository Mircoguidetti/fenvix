module k7(input clk, d, scan_ck, tm, output logic [1:0] s);
 wire ck = tm ? scan_ck : clk; always_ff @(posedge ck) s <= {s[0], d};
endmodule
