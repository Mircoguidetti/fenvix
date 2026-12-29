module m8(input clk, input signed [15:0] x, input signed [15:0] k [4], input en, output logic signed [15:0] y);
logic signed [15:0] z [4]; logic signed [33:0] a; always_comb begin a = 0; for (int i = 0; i < 4; i++) a += z[i] * k[i]; end always_ff @(posedge clk) if (en) begin z[0] <= x; for (int i = 1; i < 4; i++) z[i] <= z[i-1]; y <= a > 34'sh1fffffff ? 16'h7fff : a < -34'sh20000000 ? 16'h8000 : 16'((a + 34'sh2000) >>> 14); end
endmodule
