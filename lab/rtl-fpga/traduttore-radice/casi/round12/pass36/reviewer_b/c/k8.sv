module k8(input clk, d, scan_ck, tm, output logic [1:0] s, output logic q);
 always_ff @(posedge clk) q <= d;
 wire ck = tm ? scan_ck : clk; always_ff @(posedge ck) s <= {s[0], q};
endmodule
