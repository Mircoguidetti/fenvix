module t(input clk, input [15:0] d, input [1:0] i, j, output logic [47:0] y);  // product of two elements, in a wider sum
 logic [15:0] h [4]; always_ff @(posedge clk) h[i] <= d;
 function automatic logic [31:0] mul(input [15:0] p, q); return p * q; endfunction
 always_ff @(posedge clk) y <= y + 48'(mul(h[i], h[j]));
endmodule
