module m2(input clk, input c, input signed [31:0] x, output logic signed [31:0] y, z);
 assign y = (c ? 32'sh80000000 : x) / -32'sd1;
 always_comb begin z = 0; if (c) z = 32'sh80000000 / (x[0] ? -32'sd1 : 32'sd2); end
endmodule
