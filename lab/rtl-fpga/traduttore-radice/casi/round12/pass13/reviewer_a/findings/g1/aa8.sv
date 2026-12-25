module aa8(input clk, input [7:0] a, input [31:0] d, output logic [31:0] y);
 function automatic [7:0] f(input [7:0] x); f = x * 3; endfunction
 logic [31:0] m [0:3]; logic [7:0] n;
 always_ff @(posedge clk) begin m[f(a)] <= d; m[2'(a + 1)] <= d + 1; n = a; m[n++] <= 3; y <= m[a[1:0]] + n; end
endmodule
