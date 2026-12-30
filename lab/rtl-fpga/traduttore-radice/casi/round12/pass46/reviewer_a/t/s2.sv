module s2(input clk, input [7:0] y, input [1023:0] x, output logic [7:0] q, output logic [31:0] c);
 function automatic logic [7:0] f(input [7:0] y); f = 0; for (int i = 0; i < 8; i++) f[i ^ 1] = y[7 - i]; endfunction
 function automatic logic [31:0] crc(input [31:0] s, input [1023:0] x); logic [31:0] r; r = s; for (int k = 0; k < 40; k++) for (int i = 0; i < 1024; i++) begin logic b; b = r[31] ^ x[(i * 7 + k) % 1024]; r = {r[30:0], 1'b0}; if (b) r = r ^ 32'h04c11db7; r[(i + k) % 32] = r[(i + k) % 32] ^ b; end return r; endfunction
 localparam logic [31:0] K = crc(32'h1, {32{32'hdeadbeef}});
 always_ff @(posedge clk) begin q <= f(y); c <= c ^ K; end
endmodule
