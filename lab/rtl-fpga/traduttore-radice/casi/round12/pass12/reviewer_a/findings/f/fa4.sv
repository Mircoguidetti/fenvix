module fa4(input clk, input [7:0] a, b, output logic [7:0] y, output logic [7:0] z);
 always_ff @(posedge clk) begin static logic [7:0] cnt = 3; cnt = cnt + a; y <= cnt; end
 function static [7:0] acc(input [7:0] x); acc = x + 1; endfunction
 always_ff @(posedge clk) begin int i; i = 0; do begin z[i] <= a[i] ^ b[7-i]; i++; end while (i < 8); end
endmodule
