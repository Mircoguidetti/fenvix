module d05(input clk, input [2:0] a, output logic [31:0] o, output logic [31:0] p, output logic [63:0] q, output logic [31:0] r);
 always_comb begin case (a[1:0]) 0: o = 32'd3 ** 32'(a); 1: o = $signed(32'h80000000) % (a[0] ? -1 : 3); 2: o = 32'(2) ** (32'(a) << 4); default: o = 32'hffffffff >> (32'(a) * 11); endcase end
 always_comb begin case (a[1:0]) 0: p = $signed(32'h80000000) >>> (32'(a) + 40); 1: p = 32'd7 << (a * 32'd33); 2: p = $signed(-32'sd5) / $signed(32'(a) - 3); 3: p = $signed(-32'sd5) % $signed(32'(a) - 3+1); default: p = 32'd100 / 32'(a - 4); endcase end
 always_comb begin case (a[1:0]) 0: q = 64'h8000000000000000 / 64'(a); 1: q = $signed(64'h8000000000000000) / -64'sd1; 2: q = 64'd3 ** 64'(a * 8'd20); default: q = $signed(64'h8000000000000000) >>> (a * 8'd16); endcase end
 always_comb begin case (a[1:0]) 0: r = -32'sd2 ** $signed(32'(a) - 1); 1: r = 32'sd0 ** $signed(32'(a) - 32'sd3); 2: r = -32'sd1 ** $signed(32'(a) - 5); default: r = 32'($clog2(32'(a) - 32'd3)); endcase end
endmodule
