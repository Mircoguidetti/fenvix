module t(input clk, input [63:0] a, output logic [7:0] o, output logic [3:0] z);
 logic [3:0] s = 5; always_ff @(posedge clk) s <= s + a[3:0];
 wire [3:0] w0 = s;
 wire [3:0] w1 = w0 ^ {a[1], w0[3:1]};
 wire [3:0] w2 = w1 ^ {a[2], w1[3:1]};
 wire [3:0] w3 = w2 ^ {a[3], w2[3:1]};
 assign z = w3;
 always @(negedge w3[2]) o <= o + 1;
endmodule
