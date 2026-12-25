module e1(input clk, rst, input [7:0] a, output logic [7:0] q, output logic [3:0] n, output logic [15:0] s, output logic [7:0] lf);
 // static function var, static counters inside always, var initializers
 function [7:0] cnt(input [7:0] v); static logic [7:0] k = 8'd3; cnt = v + k; endfunction
 logic [3:0] c0 = 4'd9; always_ff @(posedge clk) begin static logic [3:0] u = 4'd2; u = u + a[0]; n <= u ^ c0; c0 <= c0 + 4'd3; end
 always_ff @(posedge clk) q <= cnt(a); always_ff @(posedge clk) begin int i; i=0; do begin s[i] <= a[i%8] ^ s[15-i]; i++; end while (i<16); end
 initial lf=8'h1; always_ff @(posedge clk) if (rst) lf<=8'h1; else lf<={lf[6:0], ^(lf & 8'b10111000)}; endmodule
